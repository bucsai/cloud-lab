data "oci_identity_availability_domains" "ads" {
  compartment_id = local.tenancy_ocid
}

# Latest Ubuntu 24.04 (aarch64) image compatible with the A1 shape.
data "oci_core_images" "ubuntu" {
  compartment_id           = local.tenancy_ocid
  operating_system         = "Canonical Ubuntu"
  operating_system_version = "24.04"
  shape                    = "VM.Standard.A1.Flex"
  sort_by                  = "TIMECREATED"
  sort_order               = "DESC"
}

resource "oci_core_instance" "vm" {
  compartment_id      = oci_identity_compartment.lab.id
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name
  display_name        = "${var.name}-vm"
  shape               = "VM.Standard.A1.Flex"

  shape_config {
    ocpus         = var.ocpus
    memory_in_gbs = var.memory_gb
  }

  source_details {
    source_type             = "image"
    source_id               = data.oci_core_images.ubuntu.images[0].id
    boot_volume_size_in_gbs = var.boot_volume_gb
  }

  create_vnic_details {
    subnet_id        = oci_core_subnet.main.id
    assign_public_ip = true # egress only, see network.tf
    hostname_label   = var.name
  }

  metadata = {
    ssh_authorized_keys = file(pathexpand(var.ssh_public_key_file))
    user_data = base64encode(templatefile("${path.module}/cloud-init.yaml", {
      cloudflared_token = var.cloudflared_token
    }))
  }

  lifecycle {
    # Don't recreate the VM when a newer image is published or cloud-init changes.
    ignore_changes = [source_details[0].source_id, metadata["user_data"]]
  }
}
