terraform {
  required_providers {
    aws     = {
      source  = "hashicorp/aws"
      version = ">= 6.54.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = ">= 2.2.0"
    }
  }
  required_version = ">= 1.0"
}
