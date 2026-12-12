locals {
  vm_name = "iac-${var.student_identifier}"
}

# 1. Cloud-init berisi SSH public key (dirender dari template)
resource "local_file" "cloud_init" {
  content = templatefile("${path.module}/cloud-init.yaml.tpl", {
    ssh_public_key = trimspace(file(pathexpand(var.ssh_public_key_path)))
  })
  filename = "${path.module}/.generated/cloud-init.yaml"
}

# 2. VM Ubuntu 24.04 dibuat lewat CLI Multipass
resource "terraform_data" "vm" {
  input = local.vm_name

  provisioner "local-exec" {
    interpreter = ["PowerShell", "-NoProfile", "-Command"]
    command     = <<-EOT
      multipass launch ${var.ubuntu_image} --name ${local.vm_name} --cpus ${var.vm_cpus} --memory ${var.vm_memory} --disk ${var.vm_disk} --cloud-init '${abspath(local_file.cloud_init.filename)}'
      if ($LASTEXITCODE -ne 0) { exit 1 }
      multipass exec ${local.vm_name} -- cloud-init status --wait | Out-Null
      exit 0
    EOT
  }

  provisioner "local-exec" {
    when        = destroy
    interpreter = ["PowerShell", "-NoProfile", "-Command"]
    command     = "multipass delete ${self.input} --purge"
  }
}

# 3. Baca IP VM setelah dibuat
data "external" "vm_ip" {
  program    = ["PowerShell", "-NoProfile", "-Command", "$j = multipass info ${local.vm_name} --format json | ConvertFrom-Json; $ip = $j.info.'${local.vm_name}'.ipv4[0]; @{ip=$ip} | ConvertTo-Json -Compress"]
  depends_on = [terraform_data.vm]
}

# 4. Inventory Ansible otomatis dari IP hasil Terraform
resource "local_file" "ansible_inventory" {
  content  = <<-EOT
    [target_servers]
    ${var.ansible_connect_host != "" ? var.ansible_connect_host : data.external.vm_ip.result.ip} ansible_port=${var.ansible_connect_port} ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/mk40_iac_key
  EOT
  filename = "${path.module}/../ansible/inventory.ini"
}