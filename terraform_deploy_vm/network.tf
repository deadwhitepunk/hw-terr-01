resource "yandex_vpc_network" "main_vpc" {
  name = "subnet-vpc-network"
}

resource "yandex_vpc_subnet" "subnet" {
  name           = "subnet-ru-central1-a"
  network_id     = var.network_id 
  zone           = "ru-central1-a"
  v4_cidr_blocks = ["10.0.1.0/24"]
}