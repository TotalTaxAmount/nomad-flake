variable "command" {
  type = string
}
variable "args" {
  type = list(string)
  default = ["Hello from Nomad"]
}
job "exec-smoke" {
  datacenters = ["homelab"]
  type = "batch"
  group "run" {
    count = 1
    volume "store" {
      type = "host"
      source = "nix-store"
      read_only = true
    }
    volume "data" {
      type = "host"
      source = "compute-data"
      read_only = false
    }
    task "run" {
      driver = "exec"
      user = "compute"
      config {
        command = var.command
        args = var.args
      }
      volume_mount {
        volume = "store"
        destination = "/nix/store"
        read_only = true
      }
      volume_mount {
        volume = "data"
        destination = "/data"
        read_only = false
      }
      resources {
        cores = 1
        memory = 256
      }
    }
  }
}
