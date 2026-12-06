variable "vm_name" {
  type        = string
  description = "Name of the Linux Virtual Machine."
}

variable "location" {
  type        = string
  description = "Azure region for the VM and NIC."
}

variable "resource_group_name" {
  type        = string
  description = "Resource Group hosting the VM."
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID where the primary NIC will attach."
}

variable "size" {
  type        = string
  description = "Azure VM size SKU."
  default     = "Standard_D2s_v5"
}

variable "admin_username" {
  type        = string
  description = "Administrator login username."
  default     = "azureuser"
}

variable "admin_ssh_public_key" {
  type        = string
  description = "Optional SSH public key; generates an ephemeral RSA 4096 key if null."
  default     = null
}

variable "os_disk_type" {
  type        = string
  description = "Managed OS disk storage type."
  default     = "Standard_LRS"
}

variable "image" {
  type = object({
    publisher = string
    offer     = string
    sku       = string
    version   = string
  })
  description = "Azure Marketplace source image reference (verified across Azure regions)."
  default = {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }
}

variable "tags" {
  type        = map(string)
  description = "Governance tags for the VM and NIC."
  default     = {}
}
