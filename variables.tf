variable "unifi_kv_mount" {
  type        = string
  description = "Required OpenBao KV v2 mount that contains the UniFi provider credentials."
}

variable "unifi_secret_path" {
  type        = string
  description = "Required OpenBao path for the UniFi provider credentials."
}

variable "object_storage_kv_mount" {
  type        = string
  description = "Required OpenBao KV v2 mount that contains the private object-storage credentials."
}

variable "object_storage_secret_path" {
  type        = string
  description = "Required OpenBao path for the private object-storage credentials."
}

variable "deployment_bucket" {
  type        = string
  description = "Private object-storage bucket containing the smart-home desired-state JSON document."
}

variable "deployment_key" {
  type        = string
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
