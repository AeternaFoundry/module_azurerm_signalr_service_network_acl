variable "signalr_service_network_acls" {
  description = <<EOT
Map of signalr_service_network_acls, attributes below
Required:
    - default_action
    - signalr_service_id
    - public_network (block):
        - allowed_request_types (optional)
        - denied_request_types (optional)
Optional:
    - private_endpoint (block):
        - allowed_request_types (optional)
        - denied_request_types (optional)
        - id (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    default_action     = string
    signalr_service_id = string
    public_network = object({
      allowed_request_types = optional(set(string))
      denied_request_types  = optional(set(string))
    })
    private_endpoint = optional(list(object({
      allowed_request_types = optional(set(string))
      denied_request_types  = optional(set(string))
      id                    = string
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
      for k, v in var.signalr_service_network_acls : (
        can(regex("^(/[^/]+/[^/]+)+$", v.signalr_service_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.signalr_service_network_acls : (
        contains(["Allow", "Deny"], v.default_action)
      )
    ])
    error_message = "must be one of: \"Allow\", \"Deny\""
  }
  validation {
    condition = alltrue([
      for k, v in var.signalr_service_network_acls : (
        v.public_network.allowed_request_types == null || (alltrue([for x in v.public_network.allowed_request_types : contains(["ClientConnection", "RESTAPI", "ServerConnection", "Trace"], x)]))
      )
    ])
    error_message = "must be one of: \"ClientConnection\", \"RESTAPI\", \"ServerConnection\", \"Trace\""
  }
  validation {
    condition = alltrue([
      for k, v in var.signalr_service_network_acls : (
        v.public_network.denied_request_types == null || (alltrue([for x in v.public_network.denied_request_types : contains(["ClientConnection", "RESTAPI", "ServerConnection", "Trace"], x)]))
      )
    ])
    error_message = "must be one of: \"ClientConnection\", \"RESTAPI\", \"ServerConnection\", \"Trace\""
  }
  validation {
    condition = alltrue([
      for k, v in var.signalr_service_network_acls : (
        v.private_endpoint == null || alltrue([for item in v.private_endpoint : (can(regex("^(/[^/]+/[^/]+)+$", item.id)))])
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.signalr_service_network_acls : (
        v.private_endpoint == null || alltrue([for item in v.private_endpoint : (item.allowed_request_types == null || (alltrue([for x in item.allowed_request_types : contains(["ClientConnection", "RESTAPI", "ServerConnection", "Trace"], x)])))])
      )
    ])
    error_message = "must be one of: \"ClientConnection\", \"RESTAPI\", \"ServerConnection\", \"Trace\""
  }
  validation {
    condition = alltrue([
      for k, v in var.signalr_service_network_acls : (
        v.private_endpoint == null || alltrue([for item in v.private_endpoint : (item.denied_request_types == null || (alltrue([for x in item.denied_request_types : contains(["ClientConnection", "RESTAPI", "ServerConnection", "Trace"], x)])))])
      )
    ])
    error_message = "must be one of: \"ClientConnection\", \"RESTAPI\", \"ServerConnection\", \"Trace\""
  }
}

