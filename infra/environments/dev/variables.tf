variable "subscription_id" {
  description = "Azure subscription ID for this environment."
  type        = string
}

variable "location" {
  description = "Approved Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group to host the environment foundation."
  type        = string
}

variable "acr_name" {
  description = "Globally unique ACR name: 5-50 lowercase alphanumeric characters."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{5,50}$", var.acr_name))
    error_message = "acr_name must be 5-50 alphanumeric characters."
  }
}

variable "acr_sku" {
  description = "ACR SKU. Basic is for a lab; select an approved SKU for production."
  type        = string
  default     = "Basic"

  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.acr_sku)
    error_message = "acr_sku must be Basic, Standard or Premium."
  }
}

variable "tags" {
  description = "Required organisation tags."
  type        = map(string)
  default     = {}
}
