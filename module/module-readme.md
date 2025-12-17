# Terraform Azure RBAC Role Assignment Module

## Description

A Terraform module for assigning **Azure RBAC roles** to Azure AD groups at various scope levels (Management Group, Subscription, Resource Group, or individual Resource).

---

## Features

- **Flexible Scoping**: Support for management group, subscription, resource group, and resource-level assignments
- **Multiple Assignments**: Assign multiple roles to a single group in one module call
- **Smart Defaults**: Empty scope automatically uses subscription or management group based on configuration
- **Clean Architecture**: Separate data sources, variables, and outputs for maintainability
- **Audit Integration**: Works seamlessly with PowerShell RBAC audit workflows

---

## Resources Managed

This module creates and manages:

- **Role Assignments** — Azure RBAC role assignments for Azure AD groups

---

## Understanding Role Assignments

A role assignment defines **WHO** can do **WHAT** at **WHERE**:

- **WHO**: Azure AD Group (via `group_object_id`)
- **WHAT**: Azure Role (via `role_definition_name`)
- **WHERE**: Scope (via `scope` parameter)

### Scope Hierarchy
```
Management Group (broadest - affects multiple subscriptions)
    ↓
Subscription (affects all resource groups in subscription)
    ↓
Resource Group (affects all resources in that resource group)
    ↓
Resource (narrowest - only that specific resource)
```

**Scope Formats:**
- Management Group: `/providers/Microsoft.Management/managementGroups/{name}`
- Subscription: `/subscriptions/{subscription-id}`
- Resource Group: `/subscriptions/{sub-id}/resourceGroups/{rg-name}`
- Resource: `/subscriptions/{sub-id}/resourceGroups/{rg}/providers/{provider}/{type}/{name}`

---

## Usage

<details>
<summary><b>Subscription-Level Reader Access</b></summary>
```hcl
module "audit_access" {
  source = "./modules/azure-rbac-assignment"

  group_object_id = "117bd9c7-xxxx-xxxx-xxxx-xxxxxxxxxxxx"

  role_assignments = {
    "reader_subscription" = {
      role_definition_name = "Reader"
      scope                = ""  # Empty = subscription scope
    }
  }
}
```

</details>

---

<details>
<summary><b>Resource Group Contributor Access</b></summary>
```hcl
module "dev_team_access" {
  source = "./modules/azure-rbac-assignment"

  group_object_id = "dev-team-guid"

  role_assignments = {
    "contributor_dev_rg" = {
      role_definition_name = "Contributor"
      scope                = "/subscriptions/xxx/resourceGroups/dev-rg"
    }
  }
}
```

</details>

---

<details>
<summary><b>Multiple Roles for One Group</b></summary>
```hcl
module "ops_team_access" {
  source = "./modules/azure-rbac-assignment"

  group_object_id = "ops-team-guid"

  role_assignments = {
    "reader_subscription" = {
      role_definition_name = "Reader"
      scope                = ""
    }
    "contributor_prod_rg" = {
      role_definition_name = "Contributor"
      scope                = "/subscriptions/xxx/resourceGroups/prod-rg"
    }
    "owner_keyvault" = {
      role_definition_name = "Owner"
      scope                = "/subscriptions/xxx/resourceGroups/security-rg/providers/Microsoft.KeyVault/vaults/prod-kv"
    }
  }
}
```

</details>

---

<details>
<summary><b>Management Group Level Assignment</b></summary>
```hcl
module "org_wide_readers" {
  source = "./modules/azure-rbac-assignment"

  group_object_id       = "finance-team-guid"
  use_management_group  = true
  management_group_name = "Production"

  role_assignments = {
    "reader_all_prod" = {
      role_definition_name = "Cost Management Reader"
      scope                = ""  # Empty = management group scope
    }
  }
}
```

</details>

**More examples**: See the root README for comprehensive scenarios.

---

## Requirements

| Name | Version |
|------|---------|
| [Terraform](https://developer.hashicorp.com/terraform/install) | >= 1.0 |
| [Azure Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs) | ~> 4.0 |

---

## Inputs

| Name | Type | Default | Required | Description |
|------|------|---------|----------|-------------|
| `group_object_id` | string | - | Yes | Object ID of the Azure AD group to assign roles to |
| `role_assignments` | map(object) | - | Yes | Map of role assignments to create |
| `use_management_group` | bool | `false` | No | Assign at management group level instead of subscription |
| `management_group_name` | string | `""` | No | Name of the management group (required if use_management_group is true) |

### role_assignments Object Structure
```hcl
role_assignments = {
  "descriptive_name" = {
    role_definition_name = string  # Azure role name
    scope                = string  # Full scope path or "" for default
  }
}
```

**Common Role Names:**
- `Reader` - View all resources
- `Contributor` - Manage resources (cannot grant access)
- `Owner` - Full control including access management
- `User Access Administrator` - Manage user access only
- `Security Admin` - Security operations
- `Cost Management Reader` - View cost data

---

## Outputs

| Name | Type | Description |
|------|------|-------------|
| `assignment_scope` | string | Default scope used for assignments (subscription or management group) |
| `role_assignments` | map(object) | Map of created role assignments with their role and scope |

---

## Default Scope Logic

When `scope = ""` in a role assignment, the module uses this logic:
```
IF scope is provided (not empty)
    USE provided scope
ELSE IF use_management_group = true
    USE management group ID
ELSE
    USE subscription ID
```

**Example Flow:**
```hcl
# Input
scope = ""
use_management_group = false

# Output
scope = "/subscriptions/47e83fc9-d9cd-4110-bbb2-9fa9de1783b2"
```

---

