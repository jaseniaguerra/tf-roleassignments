data "azurerm_subscription" "primary" {
}

data "azurerm_management_group" "tenant_root" {
  count = var.use_management_group ? 1 : 0
  name  = var.management_group_name
}