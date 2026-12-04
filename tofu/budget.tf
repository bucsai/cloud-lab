# Safety net for a Pay As You Go account: email as soon as actual spend
# reaches $0.01 in a month. Budgets themselves are free.

resource "oci_budget_budget" "zero" {
  count          = var.budget_alert_email == "" ? 0 : 1
  compartment_id = local.tenancy_ocid
  display_name   = "${var.name}-budget"
  amount         = 1
  reset_period   = "MONTHLY"
  target_type    = "COMPARTMENT"
  targets        = [local.tenancy_ocid]
}

resource "oci_budget_alert_rule" "any_spend" {
  count          = var.budget_alert_email == "" ? 0 : 1
  budget_id      = oci_budget_budget.zero[0].id
  display_name   = "${var.name}-budget-alert"
  type           = "ACTUAL"
  threshold      = 1
  threshold_type = "PERCENTAGE" # 1% of $1 = $0.01
  recipients     = var.budget_alert_email
  message        = "OCI cloud-lab is costing money. Check what is outside Always Free."
}
