import {
  for_each = var.unifi_object_ids.groups
  to       = unifi_firewall_group.homeauto[each.key]
  id       = each.value
}

import {
  for_each = var.unifi_object_ids.allow_policies
  to       = unifi_firewall_policy.homeauto_allow[each.key]
  id       = each.value
}

import {
  for_each = var.unifi_object_ids.deny_policies
  to       = unifi_firewall_policy.homeauto_deny[each.key]
  id       = each.value
}

