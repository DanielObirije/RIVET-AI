variable  "security_group_app_id" {
  type = string
} 

variable "security_group_web_id" {
    type = string
} 

variable "public_subnets_ids" {
  type = list(string)
} 

variable "private_subnets_ids" {
   type =  list(string)
} 
