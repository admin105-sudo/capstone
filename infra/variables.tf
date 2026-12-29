
variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "resource_group_name" {
  description = "Existing trainer-provided resource group"
  type        = string
}

variable "location" {
  description = "Azure deployment region"
  type        = string
  default     = "centralindia"
}

variable "team_name" {
  description = "Team identifier"
  type        = string
  default     = "16"
}

variable "vm_size" {
  description = "Azure virtual machine size"
  type        = string
  default     = "Standard_B2ls_v2"
}

variable "ssh_public_key" {
  description = "SSH public key for Linux VM access"
  type        = string
}

variable "allowed_ssh_cidr" {
  description = "Approved public IP CIDR allowed to SSH"
  type        = string

  validation {
    condition     = var.allowed_ssh_cidr != "0.0.0.0/0"
    error_message = "SSH must not be open to the entire internet."
  }
}

variable "managed_identity_id" {
  description = "Existing trainer-provided user-assigned managed identity resource ID"
  type        = string
}
