variable "group_object_id" {
  description = "Object ID of the Azure AD group"
  type        = string
}

variable "use_management_group" {
  description = "Assign at management group level instead of subscription"
  type        = bool
  default     = false
}

variable "management_group_name" {
  description = "Name of the management group (required if use_management_group is true)"
  type        = string
  default     = ""
}

variable "role_assignments" {
  description = "Map of role assignments to create"
  type = map(object({
    role_definition_name = string
    scope                = string  # Leave empty to use default scope (subscription or management group)
  }))
}