# One VCN, one subnet. The VM gets an ephemeral public IP purely for outbound
# traffic (Always Free tenancies can't create a NAT gateway). The security list
# has NO ingress rules, so nothing on the internet can reach the VM.
# All inbound access (apps + SSH) goes through the outbound-only Cloudflare Tunnel.

resource "oci_core_vcn" "main" {
  compartment_id = oci_identity_compartment.lab.id
  display_name   = "${var.name}-vcn"
  cidr_blocks    = ["10.0.0.0/16"]
  dns_label      = var.name
}

resource "oci_core_internet_gateway" "main" {
  compartment_id = oci_identity_compartment.lab.id
  vcn_id         = oci_core_vcn.main.id
  display_name   = "${var.name}-igw"
}

resource "oci_core_route_table" "main" {
  compartment_id = oci_identity_compartment.lab.id
  vcn_id         = oci_core_vcn.main.id
  display_name   = "${var.name}-rt"

  route_rules {
    destination       = "0.0.0.0/0"
    network_entity_id = oci_core_internet_gateway.main.id
  }
}

resource "oci_core_security_list" "egress_only" {
  compartment_id = oci_identity_compartment.lab.id
  vcn_id         = oci_core_vcn.main.id
  display_name   = "${var.name}-sl-egress-only"

  egress_security_rules {
    destination = "0.0.0.0/0"
    protocol    = "all"
  }

  # Intentionally no ingress_security_rules.
}

resource "oci_core_subnet" "main" {
  compartment_id    = oci_identity_compartment.lab.id
  vcn_id            = oci_core_vcn.main.id
  display_name      = "${var.name}-subnet"
  cidr_block        = "10.0.1.0/24"
  dns_label         = "subnet"
  route_table_id    = oci_core_route_table.main.id
  security_list_ids = [oci_core_security_list.egress_only.id]
}
