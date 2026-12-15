
import json
import os
import urllib.request
import boto3

secrets_manager = boto3.client("secretsmanager")

def get_slack_webhook():
    secret_arn = os.environ["SLACK_WEBHOOK_SECRET_ARN"]

    response = secrets_manager.get_secret_value(
        SecretId=secret_arn
    )

    return json.loads(response["SecretString"])["SLACK_WEBHOOK_URL"]


def send_slack_alert(message):
    webhook_url = get_slack_webhook()

    payload = {
        "text": message
    }

    request = urllib.request.Request(
        webhook_url,
        data=json.dumps(payload).encode("utf-8"),
        headers={"Content-Type": "application/json"},
        method="POST"
    )

    with urllib.request.urlopen(request, timeout=10) as response:
        if response.status != 200:
            raise Exception(
                f"Slack returned status {response.status}"
            )


def lambda_handler(event, context):

    for record in event.get("Records", []):

        sns_message = json.loads(
            record["Sns"]["Message"]
        )

        alarm_name = sns_message.get(
            "AlarmName", "Unknown Alarm"
        )

        alarm_state = sns_message.get(
            "NewStateValue", "UNKNOWN"
        )

        reason = sns_message.get(
            "NewStateReason", "No reason provided"
        )

        region = sns_message.get(
            "Region", "Unknown"
        )

        account = sns_message.get(
            "AWSAccountId", "Unknown"
        )

        emoji = (
            ":red_circle:"
            if alarm_state == "ALARM"
            else ":large_green_circle:"
        )

        message = (
            f"{emoji} *AWS CloudWatch Alert*\n\n"
            f"*Alarm:* {alarm_name}\n"
            f"*Status:* {alarm_state}\n"
            f"*Region:* {region}\n"
            f"*Account:* {account}\n"
            f"*Reason:* {reason}"
        )

        send_slack_alert(message)

    return {
        "statusCode": 200,
        "body": "Slack notification sent successfully"
    }
