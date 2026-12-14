provider "vault" {
  skip_child_token = true
}

ephemeral "vault_kv_secret_v2" "unifi" {
  mount = var.unifi_kv_mount
  name  = var.unifi_secret_path
}

ephemeral "vault_kv_secret_v2" "object_storage" {
  mount = var.object_storage_kv_mount
  name  = var.object_storage_secret_path
}

locals {
  unifi_creds     = ephemeral.vault_kv_secret_v2.unifi.data
  unifi_api_key   = try(local.unifi_creds.UNIFI_API_KEY, "")
  unifi_use_login = local.unifi_api_key == ""
}

provider "unifi" {
  api_url        = local.unifi_creds.UNIFI_API
  api_key        = local.unifi_use_login ? null : local.unifi_api_key
  username       = local.unifi_use_login ? local.unifi_creds.UNIFI_USERNAME : null
  password       = local.unifi_use_login ? local.unifi_creds.UNIFI_PASSWORD : null
  allow_insecure = lower(local.unifi_creds.UNIFI_INSECURE) == "true"
  site           = local.unifi_creds.UNIFI_SITE
}

provider "aws" {
  region                      = ephemeral.vault_kv_secret_v2.object_storage.data.S3_REGION
  access_key                  = ephemeral.vault_kv_secret_v2.object_storage.data.S3_ACCESS_KEY_ID
  secret_key                  = ephemeral.vault_kv_secret_v2.object_storage.data.S3_SECRET_ACCESS_KEY
  s3_use_path_style           = true
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_region_validation      = true
  skip_requesting_account_id  = true

  endpoints {
    s3 = ephemeral.vault_kv_secret_v2.object_storage.data.S3_ENDPOINT
  }
}
