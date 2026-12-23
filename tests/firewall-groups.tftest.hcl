mock_provider "vault" {}
mock_provider "aws" {}
mock_provider "unifi" {}

run "an_empty_list_creates_no_group" {
  command = plan

  plan_options {
    target = [unifi_firewall_group.homeauto]
  }

  override_data {
    target = data.aws_s3_object.deployment
    values = {
      body = <<-JSON
        {
          "network_names": {},
          "homeauto_firewall": {
            "enabled": true,
            "lan_main_isolation_enabled": false,
            "apple_hub_addresses": [],
            "tplink_ports": ["9999"],
            "homekit_camera_srtp_ports": []
          },
          "firewall_groups": {
            "homeauto_policy_internal_dns": { "name": "dns", "type": "address-group", "members": ["192.0.2.4"] }
          }
        }
      JSON
    }
  }

  assert {
    condition     = alltrue([for group in unifi_firewall_group.homeauto : length(group.members) > 0])
    error_message = "A firewall group without a member must not exist."
  }

  assert {
    condition = (
      contains(keys(unifi_firewall_group.homeauto), "homeauto_policy_tplink_ports") &&
      contains(keys(unifi_firewall_group.homeauto), "homeauto_policy_internal_dns")
    )
    error_message = "A list with members and a group from the deployment document must each create a group."
  }
}
