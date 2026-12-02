variable "subscription_id" {
  description = "Azure subscription identifier for the sandbox."
  type        = string
}

variable "location" {
  description = "Approved Azure deployment region."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the example resource group."
  type        = string
}

variable "tags" {
  description = "Organisation tags required by policy."
  type        = map(string)
  default     = {}
}
