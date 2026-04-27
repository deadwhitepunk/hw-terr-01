terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
    }
    
  }
}
provider "docker" {
  host  = "ssh://user@111.88.243.151:22"
  ssh_opts = ["-o", "StrictHostKeyChecking=no", "-o", "UserKnownHostsFile=/dev/null"]
}

resource "random_password" "sql_passwd" {
  length      = 16
  special     = false
  min_upper   = 1
  min_lower   = 1
  min_numeric = 1
}

resource "random_password" "sql_root_passwd" {
  length      = 16
  special     = false
  min_upper   = 1
  min_lower   = 1
  min_numeric = 1
}

resource "docker_image" "mysql" {
  name         = "mysql:8"
  keep_locally = true
}

resource "docker_container" "mysql-project" {
  image = docker_image.mysql.image_id
  name  = "mysql-project"

  ports {
    internal = 3306
    external = 3306
  }

  env = [
    "MYSQL_ROOT_PASSWORD=${random_password.sql_root_passwd.result}",
    "MYSQL_DATABASE=wordpress",
    "MYSQL_USER=wordpress",
    "MYSQL_PASSWORD=${random_password.sql_passwd.result}",
    "MYSQL_ROOT_HOST=%"
  ]
}
