# Low-Level Design — Azure Enterprise Backup & DR Automation

## Parent Input Maps (`terraform/variables.tf`)
- `var.resource_groups`, `var.virtual_networks`, `var.protected_vms`, `var.backup_vaults` (`map(object(...))`)

## Child Module Inventory (`terraform/modules/`)
| Child Module | Resources Provisioned | Key Outputs |
| :--- | :--- | :--- |
| `modules/resource_group` | `azurerm_resource_group` | `id`, `name`, `location` |
| `modules/network` | `azurerm_virtual_network`, `azurerm_subnet` | `vnet_id`, `subnet_ids` |
| `modules/linux_vm` | `azurerm_network_interface`, `azurerm_linux_virtual_machine` (`Standard_D2s_v5`, Ubuntu 22.04 LTS Gen2) | `vm_id`, `private_ip_address` |
| `modules/backup_vaults` | `azurerm_recovery_services_vault`, `azurerm_backup_policy_vm`, `azurerm_backup_policy_file_share`, `azurerm_backup_protected_vm`, `azurerm_data_protection_backup_vault` | `recovery_services_vault_id`, `data_protection_vault_id` |

## Execution & Provisioning Sequence
```mermaid
sequenceDiagram
    autonumber
    participant P as Parent (terraform/)
    participant VM as modules/linux_vm
    participant BV as modules/backup_vaults
    P->>VM: Provision Ubuntu 22.04 LTS VMs via for_each
    P->>BV: Pass protected_vm_ids map
    BV->>BV: Attach azurerm_backup_protected_vm via for_each
```
