# Plutarch bootstrap

Reusable installation and initial cluster configuration live here.

- `pxe-boot/`: boot service configuration.
- `talos-config/`: Talos configuration and Terraform for the bare-metal management cluster.
- `cilium/`: Cilium installation and bootstrap configuration.
- `proxmox-talos-cluster/`: shared Terraform module for clusters on Proxmox (production, dev and AI).

Environment-specific inputs, state and credentials belong in the sibling
`plutarch-config` repository. See each component's README for its workflow and
`AGENTS.md` for the project organisation convention.
