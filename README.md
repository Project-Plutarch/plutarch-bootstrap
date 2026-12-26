# Plutarch bootstrap

Reusable installation and initial cluster configuration live here.

- `pxe-boot/`: boot service configuration.
- `talos-config/`: Talos machine configuration and Terraform.
- `cilium/`: Cilium installation and bootstrap configuration.

Environment-specific inputs, state and credentials belong in the sibling
`plutarch-config` repository. See each component's README for its workflow and
`AGENTS.md` for the project organisation convention.
