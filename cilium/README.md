# Cilium bootstrap

`deploy-cilium.ps1` renders the pinned Cilium chart with the bootstrap settings
and applies it to the configured cluster. It reads the sibling private Talos
configuration directory, preserves existing Cilium certificate Secrets and
applies the private GatewayClass configuration when present.

Gateway API CRDs must be installed before enabling the gateway. The shared
Gateway API definitions and L2 announcement policy are in
`plutarch-management/cilium/`. Check the rendered manifest and rollout plan before
changing the network on an existing cluster. The script applies to the cluster;
rendering and review should be performed separately when a dry run is needed.
