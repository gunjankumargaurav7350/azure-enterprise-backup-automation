variable "vnet_name" {
  type        = string
  description = "Name of the Virtual Network."
}

variable "location" {
  type        = string
  description = "Azure region for the Virtual Network."
}

variable "resource_group_name" {
  type        = string
  description = "Resource Group hosting the Virtual Network."
}

variable "address_space" {
  type        = list(string)
  description = "CIDR address space for the Virtual Network."
}

variable "subnets" {
  type = map(object({
    address_prefixes = list(string)
  }))
  description = "Map of subnets inside the Virtual Network."
  default     = {}
}

variable "tags" {
  type        = map(string)
  description = "Resource tags."
  default     = {}
}
