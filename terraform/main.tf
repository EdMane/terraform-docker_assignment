terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.2"
    }
  }
}
provider "docker" {}


# block makes terraform create a docker network
resource "docker_network" "app_net" {
  name = "app_net"
}

# pull the Nginx image from Docker Hub onto my machine
# docker_image is the resource type
resource "docker_image" "nginx" {
  name         = "nginx:latest" # image to pull
  keep_locally = false          # false means that Terraform deletes the image when I run terraform destroy
}


resource "docker_container" "nginx" {
  image = docker_image.nginx.image_id
  name  = "my-nginx"
  ports {
    internal = 80          # port Nginx listens to
    external = 8080        # port on my machine
    ip       = "127.0.0.1" # bind this to Nginx 
  }

  volumes {
    host_path      = abspath("${path.module}/nginx/default.conf")
    container_path = "/etc/nginx/conf.d/default.conf"
    read_only      = true
  }

  networks_advanced {
    name = docker_network.app_net.name
  }

  depends_on = [docker_container.flask]
}

resource "docker_image" "flask" {
  name         = "flask-app:latest"
  keep_locally = false
  build {
    context = abspath("${path.module}/app")
  }

  triggers = {
    app_hash = sha1(join("", [for f in fileset("${path.module}/app", "**") : filesha1("${path.module}/app/${f}")]))
  }
}

resource "docker_container" "flask" {
  image = docker_image.flask.image_id
  name  = "flask"

  networks_advanced {
    name = docker_network.app_net.name
  }
}
