locals {
  tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
    Purpose     = "EnterpriseBackupDR"
  }
}

module "resource_groups" {
  source   = "./modules/resource_group"
  for_each = var.resource_groups

  name     = each.key
  location = coalesce(each.value.location, var.location)
  tags     = local.tags
}

module "networks" {
  source   = "./modules/network"
  for_each = var.virtual_networks

  vnet_name           = each.key
  location            = module.resource_groups[each.value.resource_group_key].location
  resource_group_name = module.resource_groups[each.value.resource_group_key].name
  address_space       = each.value.address_space
  subnets             = each.value.subnets
  tags                = local.tags
}

module "linux_vms" {
  source   = "./modules/linux_vm"
  for_each = var.protected_vms

  vm_name             = each.key
  location            = module.resource_groups[each.value.resource_group_key].location
  resource_group_name = module.resource_groups[each.value.resource_group_key].name
  subnet_id           = module.networks[each.value.vnet_key].subnet_ids[each.value.subnet_name]
  size                = each.value.size
  tags                = local.tags
}

module "backup_vaults" {
  source   = "./modules/backup_vaults"
  for_each = var.backup_vaults

  vault_name             = each.key
  dp_vault_name          = each.value.dp_vault_name
  resource_group_name    = module.resource_groups[each.value.resource_group_key].name
  location               = module.resource_groups[each.value.resource_group_key].location
  daily_retention_days   = each.value.daily_retention_days
  weekly_retention_weeks = each.value.weekly_retention_weeks
  protected_vm_ids       = { for k, v in module.linux_vms : k => v.vm_id }
  tags                   = local.tags
}
