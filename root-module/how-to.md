# Azure RBAC Role Assignments

## Description

Terraform configurations for managing **Azure RBAC role assignments** across the organization using infrastructure as code. All role assignments are version controlled and auditable.

> **Post-Deployment Note**  
> After deployment, allow **~5 minutes** for role assignments to propagate:
> 1. **Assignment Creation** — Role assignments are created in Azure
> 2. **Replication** — Assignments replicate across Azure regions
> 3. **Policy Application** — Azure AD policies are applied
> 4. **Verification** — Assignments become visible in Azure Portal
> 
> **Access Verification**: Users in assigned groups can verify access in Azure Portal or via PowerShell.

---

## Features

- **Infrastructure as Code**: All role assignments defined in version-controlled Terraform
- **Flexible Scoping**: Support for management group, subscription, resource group, and resource-level assignments
- **Audit Integration**: Works seamlessly with PowerShell RBAC audit module
- **Multiple Groups**: Manage assignments for multiple teams in a single repository
- **Principle of Least Privilege**: Grant minimum permissions needed
- **Comprehensive Documentation**: Clear examples and troubleshooting guides

---

## Resources Managed

This repository creates and manages:

- **Role Assignments** — Azure RBAC permissions for Azure AD groups at various scopes

---
---

## Quick Start

### 1. Clone Repository
```bash
git clone <repository-url>
cd <repository-name>
```

### 2. Initialize Terraform
```bash
terraform init
```

### 3. Review Configuration
Open `main.tf` and verify the module configurations.

### 4. Plan Changes
```bash
terraform plan
```

### 5. Apply Changes
```bash
terraform apply
```

Type `yes` when prompted to confirm.

---
## Usage

> **Note:** Replace `C:\\git\\tf-roleassignments\\module` with the specific module path or version you want to use in the source.

## Examples

<details>
<summary><b>Example 1: Assign Contributor at resource group level</b></summary>


```hcl
module "developers_rg_access" {
  source = "./modules/azure-rbac-assignment"

  group_object_id = "87654321-4321-4321-4321-cba987654321"

  role_assignments = {
    "contributor_dev_rg" = {
      role_definition_name = "Contributor"
      scope                = "/subscriptions/12345678-1234-1234-1234-123456789abc/resourceGroups/dev-rg"
    }
  }
}
```
</details>

<details>
<summary><b>Example 2: Multiple roles across different resource groups</b></summary>

```hcl
module "ops_team_access" {
  source = "./modules/azure-rbac-assignment"

  group_object_id = "11111111-2222-3333-4444-555555555555"

  role_assignments = {
    "contributor_prod_rg" = {
      role_definition_name = "Contributor"
      scope                = "/subscriptions/12345678-1234-1234-1234-123456789abc/resourceGroups/prod-rg"
    }
    "reader_monitoring_rg" = {
      role_definition_name = "Reader"
      scope                = "/subscriptions/12345678-1234-1234-1234-123456789abc/resourceGroups/monitoring-rg"
    }
    "contributor_staging_rg" = {
      role_definition_name = "Contributor"
      scope                = "/subscriptions/12345678-1234-1234-1234-123456789abc/resourceGroups/staging-rg"
    }
  }
}
```
</details>

<details>
<summary><b>Example 3: Using data source to get resource group dynamically</b></summary>

```hcl
data "azurerm_resource_group" "example" {
  name = "my-resource-group"
}

module "dynamic_rg_access" {
  source = "./modules/azure-rbac-assignment"

  group_object_id = "99999999-8888-7777-6666-555555555555"

  role_assignments = {
    "reader_dynamic_rg" = {
      role_definition_name = "Reader"
      scope                = data.azurerm_resource_group.example.id
    }
  }
}
```
</details>

<details>
<summary><b>Example 4: Mixed scopes - subscription, resource group, and specific resource</b></summary>


```hcl
module "security_team_access" {
  source = "./modules/azure-rbac-assignment"

  group_object_id = "aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee"

  role_assignments = {
    "reader_subscription" = {
      role_definition_name = "Reader"
      scope                = ""  # Empty = subscription scope
    }
    "contributor_network_rg" = {
      role_definition_name = "Contributor"
      scope                = "/subscriptions/12345678-1234-1234-1234-123456789abc/resourceGroups/network-rg"
    }
    "owner_keyvault" = {
      role_definition_name = "Owner"
      scope                = "/subscriptions/12345678-1234-1234-1234-123456789abc/resourceGroups/security-rg/providers/Microsoft.KeyVault/vaults/my-keyvault"
    }
  }
}
```
</details>

<details>
<summary><b>Example 5: Assign Reader at subscription level</b></summary>

```hcl
module "cis-access" {
  source = "./modules/"

  group_object_id = "117bd9c7-edfb-4116-95c2-5a957abf9b2f" #AZURE-CLOUD-SUPPORT

  role_assignments = {
    "reader_subscription" = {
      role_definition_name = "Reader"
      scope                = "47e83fc9-d9cd-4110-bbb2-9fa9de1783b2"
    }
  }
}
```
</details>

<details>
<summary><b>Example 6: Assign multiple roles to different group</b></summary>

```hcl
module "developers_access" {
  source = "./modules/"

  group_object_id = "11111111-2222-3333-4444-555555555555"

  role_assignments = {
    "contributor_dev_rg" = {
      role_definition_name = "Contributor"
      scope                = "/subscriptions/12345678-1234-1234-1234-123456789abc/resourceGroups/dev-rg"
    }
    "reader_prod_rg" = {
      role_definition_name = "Reader"
      scope                = "/subscriptions/12345678-1234-1234-1234-123456789abc/resourceGroups/prod-rg"
    }
  }
}
```
</details>

<details>
<summary><b>Example 7: Management group level assignment</b></summary>

```hcl
module "org_wide_readers" {
  source = "./modules/"

  group_object_id      = "99999999-8888-7777-6666-555555555555"
  use_management_group = true
  management_group_name = "Tenant Root Group"

  role_assignments = {
    "reader_tenant" = {
      role_definition_name = "Reader"
      scope                = ""
    }
  }
}
```
</details>

<details>
<summary><b>Example 8: Specific Resource Access (Key Vault)</b></summary>
```hcl
module "keyvault_admins" {
  source = "./modules/azure-rbac-assignment"

  group_object_id = "66666666-xxxx-xxxx-xxxx-xxxxxxxxxxxx"  # KEYVAULT-ADMINS

  role_assignments = {
    "owner_prod_keyvault" = {
      role_definition_name = "Owner"
      scope                = "/subscriptions/47e83fc9-xxxx-xxxx-xxxx-xxxxxxxxxxxx/resourceGroups/security-rg/providers/Microsoft.KeyVault/vaults/prod-kv"
    }
  }
}
``

</details>

---

## Environment Setup

### Prerequisites

- Terraform >= 1.0
- Azure CLI configured with valid credentials or Azure PowerShell
- Owner or User Access Administrator role at target scope
- Azure AD group Object IDs

### Getting Group Object IDs

**Using PowerShell:**
```powershell
# Find specific group
Get-AzADGroup -DisplayName "Security-Team" | Select-Object Id, DisplayName

# List all groups
Get-AzADGroup | Select-Object Id, DisplayName | Sort-Object DisplayName
```

**Using Azure CLI:**
```bash
# Find specific group
az ad group show --group "Security-Team" --query objectId -o tsv

# List all groups
az ad group list --query "[].{Name:displayName, ObjectId:objectId}" -o table
```

---

## Documentation

| Document | Description |
|----------|-------------|
| **[Getting Started](docs/getting-started.md)** | Prerequisites, setup instructions, and first deployment |
| **[Usage Examples](docs/usage-examples.md)** | Comprehensive role assignment examples |
| **[Common Roles](docs/common-roles.md)** | Azure built-in roles and their use cases |
| **[Troubleshooting](docs/troubleshooting.md)** | Common issues and solutions |

---

## Requirements

| Name | Version |
|------|---------|
| [Terraform](https://developer.hashicorp.com/terraform/install) | >= 1.0 |
| [Azure Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs) | ~> 3.0 |


---

## Inputs

| Name | Type | Default | Required | Description |
|------|------|---------|----------|-------------|
| `group_object_id` | string | - | Yes | Object ID of the Azure AD group to assign roles to |
| `role_assignments` | map(object) | - | Yes | Map of role assignments to create |
| `use_management_group` | bool | `false` | No | Assign at management group level instead of subscription |
| `management_group_name` | string | `""` | No | Name of the management group (required if use_management_group is true) |

---

## Outputs

| Name | Type | Description |
|------|------|-------------|
| `assignment_scope` | string | Default scope used for assignments (subscription or management group) |
| `role_assignments` | map(object) | Map of created role assignments with their role and scope |



## Common Azure Roles

| Role | Description | Typical Use Case |
|------|-------------|------------------|
| **Reader** | View all resources | Auditing, monitoring, compliance teams |
| **Contributor** | Create and manage resources | Development, operations teams |
| **Owner** | Full control including access | Administrators, break-glass accounts |
| **User Access Administrator** | Manage user access only | Security teams managing permissions |
| **Security Admin** | View and update security settings | Security operations |
| **Cost Management Reader** | View cost and usage data | Finance, cost optimization teams |

[View all built-in roles](https://learn.microsoft.com/en-us/azure/role-based-access-control/built-in-roles)

---

## Getting Scope Paths

### Subscription Scope
```powershell
$subId = (Get-AzSubscription -SubscriptionName "your-subscription").Id
$scope = "/subscriptions/$subId"
```

### Resource Group Scope
```powershell
$rg = Get-AzResourceGroup -Name "my-resource-group"
$scope = $rg.ResourceId
# Result: /subscriptions/xxx/resourceGroups/my-resource-group
```

### Resource Scope
```powershell
$resource = Get-AzResource -ResourceGroupName "prod-rg" -ResourceName "my-storage" -ResourceType "Microsoft.Storage/storageAccounts"
$scope = $resource.ResourceId
```

### Management Group Scope
```powershell
Get-AzManagementGroup
# Scope format: /providers/Microsoft.Management/managementGroups/{management-group-name}
```

---

## Workflow

### Making Changes

1. **Edit `main.tf`**: Add/modify/remove module blocks
2. **Validate**: Run `terraform validate`
3. **Plan**: Run `terraform plan` and review changes
4. **Apply**: Run `terraform apply` after review
5. **Verify**: Check Azure Portal or use PowerShell

### Verifying Assignments
```powershell
# Check assignments for a specific group
Get-AzRoleAssignment -ObjectId "group-object-id" | Select-Object RoleDefinitionName, Scope

# Check all assignments in subscription
Get-AzRoleAssignment | Where-Object {$_.ObjectType -eq "Group"} | Select-Object DisplayName, RoleDefinitionName, Scope
```

---

## Integration with Security Audit

This Terraform configuration works alongside your PowerShell RBAC audit module:

### Audit Workflow

1. **Initial Audit**: Run PowerShell module to discover existing assignments
```powershell
   Invoke-AzureRBACPrivilegeAudit -SubscriptionId "xxx"
```

2. **Define Desired State**: Create Terraform configurations based on audit

3. **Apply Changes**: Use Terraform to implement desired state
```bash
   terraform apply
```

4. **Verify**: Run PowerShell audit again to confirm changes

5. **Monitor**: Compare Terraform state with audit results regularly

---

## Security Best Practices

### 1. Principle of Least Privilege
Grant only the minimum permissions required:
```hcl
# Good - specific scope
scope = "/subscriptions/xxx/resourceGroups/dev-rg"

# Avoid unless necessary
scope = ""  # entire subscription
```

### 2. Use Groups, Not Users
Always assign roles to groups, never to individual users.

### 3. Separate Environments
Use different groups for dev/staging/production access.

### 4. Regular Audits
Use your PowerShell audit module to regularly review assignments.

### 5. Break-Glass Accounts
Maintain emergency admin access with strict monitoring.

### 6. Documentation
Document the purpose of each assignment with comments.

---

## Troubleshooting

### Error: "Insufficient privileges"
**Solution**: Verify you have Owner or User Access Administrator role:
```powershell
Get-AzRoleAssignment -SignInName your-email@domain.com | Where-Object {$_.RoleDefinitionName -in @("Owner", "User Access Administrator")}
```

### Error: "Group not found"
**Solution**: Verify the group Object ID:
```powershell
Get-AzADGroup -ObjectId "your-group-id"
```

### Error: "Invalid scope format"
**Solution**: Use full path format:
```hcl
# Wrong
scope = "47e83fc9-xxxx-xxxx-xxxx-xxxxxxxxxxxx"

# Correct
scope = "/subscriptions/47e83fc9-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
```

---

## Useful Commands
```bash
# Initialize/update modules
terraform init -upgrade

# Format code
terraform fmt -recursive

# Validate configuration
terraform validate

# Plan with detailed output
terraform plan -out=tfplan

# Apply saved plan
terraform apply tfplan

# Show current state
terraform show

# List all resources
terraform state list
```

---

## Support Resources

- [Azure RBAC Documentation](https://learn.microsoft.com/en-us/azure/role-based-access-control/)
- [Terraform Azure Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [Module Documentation](./modules/azure-rbac-assignment/README.md)