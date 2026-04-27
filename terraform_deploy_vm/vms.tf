resource "yandex_compute_instance" "manager" {
  count = 1

  name        = format("manager-%02d", count.index + 1)
  hostname    = format("manager-%02d", count.index + 1)
  description = format("manager-%02d", count.index + 1)
  folder_id   = var.folder_id
  zone        = "ru-central1-a"
  platform_id = "standard-v2"

  allow_stopping_for_update = true

  resources {
    cores         = 2
    core_fraction = 100
    memory        = 4
  }

  boot_disk {
    initialize_params {
      image_id = var.image_id
      size     = 30
      type     = "network-ssd"
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.subnet.id
    nat                = true
  }
  
  scheduling_policy { preemptible = true }

  metadata = {
      user-data          = file("./cloud-init.yml")
      serial-port-enable = 1
    }
}

# Fill ansible inventory
resource "local_file" "inventory" {
  content  = <<-XYZ
[managers]
%{for vm in yandex_compute_instance.manager~}
${vm.network_interface.0.nat_ip_address}
%{endfor~}

[all:vars]
ansible_user=user
ansible_ssh_private_key_file=~/.ssh/id_ed25519
ansible_python_interpreter=/usr/bin/python3
ansible_ssh_common_args='-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null'
XYZ
  filename = "../ansible/inventory.ini"
}

resource "null_resource" "ansible_config" {
   depends_on = [
     yandex_compute_instance.manager,
     local_file.inventory
   ]

   provisioner "local-exec" {
     command = "ANSIBLE_HOST_KEY_CHECKING=False ansible-playbook -i ../ansible/inventory.ini ../ansible/playbook.yml"
   }
}