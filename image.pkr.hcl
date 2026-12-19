packer {
  required_plugins {
    yandex = {
      source  = "github.com/hashicorp/yandex"
      version = "= 1.1.3"
    }
    ansible = {
      source  = "github.com/hashicorp/ansible"
      version = "= 1.1.6"
    }
  }
}

variable "folder_id" { type = string }
variable "subnet_id" { type = string }
variable "zone" {
  type    = string
  default = "ru-central1-a"
}

source "yandex" "lab13" {
  folder_id              = var.folder_id
  subnet_id              = var.subnet_id
  zone                   = var.zone
  source_image_family    = "ubuntu-2404-lts"
  source_image_folder_id = "standard-images"
  ssh_username           = "ubuntu"
  ssh_private_key_file   = ".local/packer_rsa"
  metadata = {
    "user-data" = <<-EOT
      #cloud-config
      users:
        - name: ubuntu
          groups: sudo
          shell: /bin/bash
          sudo: 'ALL=(ALL) NOPASSWD:ALL'
          ssh_authorized_keys:
            - ${trimspace(file(".local/packer_rsa.pub"))}
    EOT
  }
  use_ipv4_nat    = true
  image_name      = "lab13-dorosev-${formatdate("YYYYMMDDhhmmss", timestamp())}"
  image_family    = "lab13-dorosev"
  disk_type       = "network-hdd"
  disk_size_gb    = 10
  instance_cores  = 2
  instance_mem_gb = 2
}

build {
  sources = ["source.yandex.lab13"]
  provisioner "ansible" {
    playbook_file    = "build-image.yml"
    user             = "ubuntu"
    ansible_env_vars = ["ANSIBLE_SSH_ARGS=-F /dev/null"]
  }
  post-processor "manifest" {
    output     = "manifest.json"
    strip_path = true
  }
}
