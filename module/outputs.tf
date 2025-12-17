output "assignment_scope" {
  description = "Scope used for assignments"
  value       = var.use_management_group ? data.azurerm_management_group.tenant_root[0].id : "/subscriptions/${data.azurerm_subscription.primary.subscription_id}"
}

output "role_assignments" {
  description = "Created role assignments"
  value = {
    for k, v in azurerm_role_assignment.group_assignments : k => {
      role  = v.role_definition_name
      scope = v.scope
    }
  }
}