resource "azurerm_role_assignment" "group_assignments" {
  for_each = var.role_assignments

  scope = each.value.scope != "" ? each.value.scope : (
    var.use_management_group ? 
    data.azurerm_management_group.tenant_root[0].id : 
    "/subscriptions/${data.azurerm_subscription.primary.subscription_id}"
  )
  role_definition_name = each.value.role_definition_name
  principal_id         = var.group_object_id
}