variable "location" {
  type        = string
  description = "Primary Azure region."
  default     = "centralindia"
}

variable "environment" {
  type        = string
  description = "Environment tier (dev, uat, prod)."
  default     = "prod"
}

variable "daily_retention_days" {
  type        = number
  description = "Number of days to retain daily VM backups."
  default     = 30
}

variable "weekly_retention_weeks" {
  type        = number
  description = "Number of weeks to retain weekly VM backups."
  default     = 12
}
