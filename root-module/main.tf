# Example 1: Assign Reader at subscription level
module "cis-access" {
  source = "C:\\git\\tf-roleassignments\\module"

  group_object_id = "117bd9c7-edfb-4116-95c2-5a957abf9b2f" #AZURE-CLOUD-SUPPORT

  role_assignments = {
    "reader_subscription" = {
      role_definition_name = "Reader"
      scope                = ""
    }
  }
}

