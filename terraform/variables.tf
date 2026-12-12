variable "student_identifier" {
  description = "NIM atau kode kelompok (huruf kecil/angka/strip) untuk penamaan unik resource"
  type        = string
}

variable "ssh_public_key_path" {
  description = "Lokasi kunci publik SSH Ed25519 yang ditanam ke VM"
  type        = string
  default     = "~/.ssh/mk40_iac_key.pub"
}

variable "vm_cpus" {
  type    = number
  default = 2
}

variable "vm_memory" {
  type    = string
  default = "2GiB"
}

variable "vm_disk" {
  type    = string
  default = "10GiB"
}

variable "ubuntu_image" {
  description = "Image Ubuntu Multipass (24.04 LTS = noble)"
  type        = string
  default     = "24.04"
}

variable "ansible_connect_host" {
  description = "Alamat yang dipakai Ansible untuk SSH. Kosong = pakai IP VM langsung."
  type        = string
  default     = ""
}

variable "ansible_connect_port" {
  description = "Port SSH yang dipakai Ansible (2222 jika lewat jembatan Windows)."
  type        = number
  default     = 22
}