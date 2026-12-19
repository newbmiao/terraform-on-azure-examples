variable "origins" {
  type = map(object({
    origin_group_key = string
    host_name        = string
  }))
}

variable "routes" {
  type = map(object({
    origin_group_key  = string
    custom_domain     = string
    patterns_to_match = list(string)
  }))
}

variable "security_policies" {
  type = map(object({
    domains = list(string)
  }))
}

variable "retire_relay_old" {
  type        = bool
  default     = false
  description = "Remove the old Relay Origin from the desired configuration after traffic has moved."
}
