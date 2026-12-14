terraform {
  required_version = ">= 1.11"

  # Terrakube supplies these from TF_CLOUD_HOSTNAME and TF_CLOUD_ORGANIZATION.
  cloud {
    workspaces {
      name = "tf-smarthome"
    }
  }

  required_providers {
    unifi = {
      source  = "ubiquiti-community/unifi"
      version = "~> 0.65"
    }
    vault = {
      source  = "hashicorp/vault"
      version = "~> 5.10"
    }
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}
