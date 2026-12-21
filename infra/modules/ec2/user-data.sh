#!/bin/bash
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

apt-get update -y
apt-get upgrade -y

apt-get install -y \
  ca-certificates \
  curl \
  docker.io \
  jq \
  openssl \
  postgresql-client \
  unzip

ARCH=$(dpkg --print-architecture)

case "$ARCH" in
  amd64) AWSCLI_ARCH="x86_64" ;;
  arm64) AWSCLI_ARCH="aarch64" ;;
  *)
    echo "Unsupported architecture: $ARCH" >&2
    exit 1
    ;;
esac

curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-$${AWSCLI_ARCH}.zip" -o /tmp/awscliv2.zip
unzip -q /tmp/awscliv2.zip -d /tmp
/tmp/aws/install
rm -rf /tmp/aws /tmp/awscliv2.zip

mkdir -p /usr/local/lib/docker/cli-plugins
curl -fsSL "https://github.com/docker/compose/releases/latest/download/docker-compose-linux-$${AWSCLI_ARCH}" \
  -o /usr/local/lib/docker/cli-plugins/docker-compose
chmod +x /usr/local/lib/docker/cli-plugins/docker-compose

systemctl enable docker
systemctl start docker

REGION="${region}"
export AWS_DEFAULT_REGION="$REGION"

mkdir -p /opt/ops/data /opt/ops/config

# The data volume is attached after launch, so wait for the block device.
DATA_DEVICE=""
for _ in $(seq 1 60); do
  for candidate in /dev/nvme1n1 /dev/sdf /dev/xvdf; do
    if [ -b "$candidate" ]; then
      DATA_DEVICE="$candidate"
      break 2
    fi
  done
  sleep 2
done

if [ -z "$DATA_DEVICE" ]; then
  echo "Persistent data volume did not attach" >&2
  exit 1
fi

if ! blkid "$DATA_DEVICE" >/dev/null 2>&1; then
  mkfs.ext4 -L ops-data "$DATA_DEVICE"
fi

if ! mountpoint -q /opt/ops/data; then
  mount -L ops-data /opt/ops/data
fi

if ! grep -q "LABEL=ops-data" /etc/fstab; then
  echo "LABEL=ops-data /opt/ops/data ext4 defaults,nofail 0 2" >> /etc/fstab
fi

mkdir -p /opt/ops/data/jaeger
chown 10001:10001 /opt/ops/data/jaeger

get_secret_json() {
  aws secretsmanager get-secret-value --secret-id "$1" --query SecretString --output text
}

CLOUDFLARE_SECRET_JSON=$(get_secret_json "${cloudflare_tunnel_secret_arn}")
CLOUDFLARE_TUNNEL_TOKEN=$(printf '%s' "$CLOUDFLARE_SECRET_JSON" | jq -r '.CLOUDFLARE_TUNNEL_TOKEN')

GRAFANA_SECRET_JSON=$(get_secret_json "${grafana_otlp_auth_secret_arn}")
GRAFANA_OTLP_AUTH_RAW=$(printf '%s' "$GRAFANA_SECRET_JSON" | jq -r '.GRAFANA_OTLP_AUTH')
GRAFANA_OTLP_AUTH_B64=$(printf '%s' "$GRAFANA_OTLP_AUTH_RAW" | base64 | tr -d '\n')

DATABASE_SECRET_JSON=$(get_secret_json "${database_secret_arn}")
DATABASE_URL=$(printf '%s' "$DATABASE_SECRET_JSON" | jq -r '.DATABASE_URL')

# Generated credentials live in Secrets Manager so a replacement instance reuses them.
FLAGSMITH_SECRET_JSON=$(get_secret_json "${flagsmith_secret_arn}" 2>/dev/null || true)
if ! printf '%s' "$FLAGSMITH_SECRET_JSON" | jq -e '.FLAGSMITH_DB_PASSWORD and .FLAGSMITH_DJANGO_SECRET_KEY' >/dev/null 2>&1; then
  FLAGSMITH_SECRET_JSON=$(jq -n \
    --arg db_password "$(openssl rand -hex 24)" \
    --arg django_secret_key "$(openssl rand -hex 40)" \
    '{FLAGSMITH_DB_PASSWORD: $db_password, FLAGSMITH_DJANGO_SECRET_KEY: $django_secret_key}')
  aws secretsmanager put-secret-value \
    --secret-id "${flagsmith_secret_arn}" \
    --secret-string "$FLAGSMITH_SECRET_JSON" >/dev/null
fi

FLAGSMITH_DB_PASSWORD=$(printf '%s' "$FLAGSMITH_SECRET_JSON" | jq -r '.FLAGSMITH_DB_PASSWORD')
FLAGSMITH_DJANGO_SECRET_KEY=$(printf '%s' "$FLAGSMITH_SECRET_JSON" | jq -r '.FLAGSMITH_DJANGO_SECRET_KEY')

psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -c \
  "DO \$\$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'flagsmith') THEN CREATE ROLE flagsmith LOGIN PASSWORD '$FLAGSMITH_DB_PASSWORD'; ELSE ALTER ROLE flagsmith WITH LOGIN PASSWORD '$FLAGSMITH_DB_PASSWORD'; END IF; END \$\$;"

if [ "$(psql "$DATABASE_URL" -tAc "SELECT 1 FROM pg_database WHERE datname = 'flagsmith'")" != "1" ]; then
  psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -c "CREATE DATABASE flagsmith OWNER flagsmith"
fi

FLAGSMITH_DATABASE_URL=$(
  python3 - "$DATABASE_URL" "$FLAGSMITH_DB_PASSWORD" <<'PY'
import sys
import urllib.parse

url = urllib.parse.urlparse(sys.argv[1])
password = urllib.parse.quote(sys.argv[2], safe="")
netloc = f"flagsmith:{password}@{url.hostname}"
if url.port:
    netloc += f":{url.port}"
print(urllib.parse.urlunparse(url._replace(netloc=netloc, path="/flagsmith")))
PY
)

cat > /opt/ops/.env <<EOF
CLOUDFLARE_TUNNEL_TOKEN=$CLOUDFLARE_TUNNEL_TOKEN
GRAFANA_OTLP_ENDPOINT=${grafana_otlp_endpoint}
GRAFANA_OTLP_AUTH="Basic $GRAFANA_OTLP_AUTH_B64"
FLAGSMITH_DATABASE_URL=$FLAGSMITH_DATABASE_URL
FLAGSMITH_DJANGO_SECRET_KEY=$FLAGSMITH_DJANGO_SECRET_KEY
EOF
chmod 600 /opt/ops/.env

cat > /opt/ops/docker-compose.yml <<'COMPOSE'
${compose_content}
COMPOSE

cat > /opt/ops/config/otel-config.yaml <<'OTEL'
${otel_config}
OTEL

cd /opt/ops
docker compose pull
docker compose up -d

echo "Ops bootstrap completed for ${name}"
