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
    }))
    workers = map(object({
      install_disk = string
      hostname     = optional(string)
      ip           = string
    }))
  })
}

variable "talos_extensions" {
  description = "Drivers for the Talos Image"
  type        = list(string)
}
