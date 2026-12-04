output "instance_id" {
  value = oci_core_instance.vm.id
}

output "private_ip" {
  value = oci_core_instance.vm.private_ip
}

output "image" {
  value = data.oci_core_images.ubuntu.images[0].display_name
}

output "compartment_id" {
  value = oci_identity_compartment.lab.id
}
