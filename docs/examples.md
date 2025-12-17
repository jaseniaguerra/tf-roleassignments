# Role Assignment Usage Examples

Comprehensive examples for deploying role assignments with this terraform module.

> **Note:** Replace version `v1.0.0` with the specific release version you want to use in the source. 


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
      scope                = "" #no need for value, it will automatically add to the subscription the id is set to in the providers.tf
    }
  }
}
```
</details>

<details>
<summary><b>Example 6: Assign multiple roles to different resource groups </b></summary>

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