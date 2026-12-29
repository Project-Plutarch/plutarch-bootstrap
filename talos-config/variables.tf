variable "cluster_name" {
  description = "A name to provide for the Talos cluster"
  type        = string
}

variable "cluster_endpoint" {
  description = "The endpoint for the Talos cluster"
  type        = string
}

variable "talos_vip" {
  description = "Optional Layer 2 VIP address and interface shared by the control-plane nodes"
  type = object({
    address   = string
    interface = string
  })
  default = null
}

variable "node_data" {
  description = "A map of node data"
  type = object({
    controlplanes = map(object({
      vip_interface = optional(string)
      install_disk  = string
      hostname      = optional(string)
      ip            = string
      network = optional(object({
        interface   = string
        address     = string
        gateway     = string
        nameservers = list(string)
      }))
    }))
    workers = map(object({
      install_disk = string
      hostname     = optional(string)
      ip           = string
      network = optional(object({
        interface   = string
        address     = string
        gateway     = string
        nameservers = list(string)
      }))
    }))
  })
}

variable "talos_extensions" {
  description = "Drivers for the Talos Image"
  type        = list(string)
}

variable "pod_subnets" {
  description = "Optional Pod CIDRs. Leave unset for the Talos default. Only for new clusters."
  type        = list(string)
  default     = null
}

variable "service_subnets" {
  description = "Optional Service CIDRs. Leave unset for the Talos default. Only for new clusters."
  type        = list(string)
  default     = null
}

variable "node_subnets" {
  description = "Optional node network CIDRs used to select the kubelet and etcd addresses."
  type        = list(string)
  default     = null
}

variable "control_plane_patches" {
  description = "Optional extra Talos config patches (YAML) applied to every control-plane node."
  type        = list(string)
  default     = []
}
