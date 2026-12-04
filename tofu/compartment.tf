# All lab resources except the budget live in this compartment (budgets must be in the root).
resource "oci_identity_compartment" "lab" {
  compartment_id = local.tenancy_ocid
  name           = var.name
  description    = "cloud-lab VM and network, managed by OpenTofu"
  enable_delete  = true # lets `tofu destroy` remove it
}
