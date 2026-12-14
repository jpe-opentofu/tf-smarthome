variable "unifi_kv_mount" {
  type        = string
  default     = "secret"
  description = "OpenBao KV v2 mount that contains the UniFi provider credentials."
}

variable "unifi_secret_path" {
  type        = string
  default     = "infrastructure/unifi"
  description = "OpenBao path for the UniFi provider credentials."
}

variable "object_storage_kv_mount" {
  type        = string
  default     = "secret"
  description = "OpenBao KV v2 mount that contains the private object-storage credentials."
}

variable "object_storage_secret_path" {
  type        = string
  default     = "platform/object-storage"
  description = "OpenBao path for the private object-storage credentials."
}

variable "deployment_bucket" {
  type        = string
  default     = "iac-inventory"
  description = "Private object-storage bucket containing the smart-home desired-state JSON document."
}

variable "deployment_key" {
  type        = string
  default     = "smarthome.json"
  description = "Private object-storage key for the smart-home desired-state JSON document."
}

variable "unifi_object_ids" {
  type = object({
    groups         = optional(map(string), {})
    allow_policies = optional(map(string), {})
    deny_policies  = optional(map(string), {})
  })
  default     = {}
  description = "One-time import IDs keyed by for_each instance key; each value is the source state's id attribute."
}
