terraform {
  backend "local" {
    path = "../../plutarch-config/bootstrap/talos-config/terraform.tfstate"
  }

  required_providers {
    talos = {
      source  = "siderolabs/talos"
      version = "0.12.0"
    }
  }
}

provider "talos" {}
