variable "eventgrid_partner_namespaces" {
  description = <<EOT
Map of eventgrid_partner_namespaces, attributes below
Required:
    - location
    - name
    - partner_registration_id
    - resource_group_name
Optional:
    - local_authentication_enabled
    - partner_topic_routing_mode
    - public_network_access
    - tags
    - inbound_ip_rule (block):
        - action (optional)
        - ip_mask (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location                     = string
    name                         = string
    partner_registration_id      = string
    resource_group_name          = string
    local_authentication_enabled = optional(bool)
    partner_topic_routing_mode   = optional(string)
    public_network_access        = optional(string)
    tags                         = optional(map(string))
    inbound_ip_rule = optional(list(object({
      action  = optional(string)
      ip_mask = string
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_partner_namespaces : (
        v.inbound_ip_rule == null || (length(v.inbound_ip_rule) <= 16)
      )
    ])
    error_message = "Each inbound_ip_rule list must contain at most 16 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_partner_namespaces : (
        (length(v.name) > 0) && (can(regex("^[-a-zA-Z0-9]{3,50}$", v.name)))
      )
    ])
    error_message = "all of: must not be empty; `name` must be 3 - 50 characters long, contain only letters, numbers and hyphens."
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_partner_namespaces : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_partner_namespaces : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_partner_namespaces : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_partner_namespaces : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_partner_namespaces : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_partner_namespaces : (
        v.inbound_ip_rule == null || alltrue([for item in v.inbound_ip_rule : (item.action == null || (contains(["Allow"], item.action)))])
      )
    ])
    error_message = "must be one of: \"Allow\""
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_partner_namespaces : (
        v.partner_topic_routing_mode == null || (contains(["ChannelNameHeader", "SourceEventAttribute"], v.partner_topic_routing_mode))
      )
    ])
    error_message = "must be one of: \"ChannelNameHeader\", \"SourceEventAttribute\""
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_partner_namespaces : (
        v.public_network_access == null || (contains(["Disabled", "Enabled"], v.public_network_access))
      )
    ])
    error_message = "must be one of: \"Disabled\", \"Enabled\""
  }
  validation {
    condition = alltrue([
      for k, v in var.eventgrid_partner_namespaces : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 6 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

