variable "region" {
  type        = string
  default     = "us-east-1"
  description = "AWS region (us-east-1 keeps TLC downloads fast and has the widest service availability)."
}

variable "project" {
  type    = string
  default = "nyc-mobility"
}

variable "env" {
  type        = string
  default     = "dev"
  description = "Environment name; maps to the mobility_<env> Unity Catalog catalog."

  validation {
    condition     = contains(["dev", "prod"], var.env)
    error_message = "env must be dev or prod."
  }
}

variable "budget_limit_usd" {
  type        = number
  default     = 25
  description = "Monthly cost budget for this project in USD."
}

variable "budget_alert_email" {
  type        = string
  description = "Email address that receives AWS Budgets alerts."
}

variable "databricks_uc_master_role_arn" {
  type        = string
  description = "Databricks Unity Catalog master role ARN. Copy it from the current Databricks docs / storage credential UI; do not guess it."
}

variable "uc_external_id" {
  type        = string
  description = "External ID for the trust policy (shown by Databricks when you create the storage credential)."
}

variable "enable_self_assume" {
  type        = bool
  default     = false
  description = "IAM rejects a trust policy naming a role that does not exist yet. Apply once with false, create the storage credential in Databricks, then set true and apply again."
}
