#cloud-config
# Dihasilkan Terraform: menanam kunci publik Lab 6 ke user default `ubuntu`
ssh_authorized_keys:
  - ${ssh_public_key}
