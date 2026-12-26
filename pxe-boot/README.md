# PXE boot service

`compose.yaml` defines the Talos boot service. `.env.example` lists the expected
inputs; actual values belong in the ignored sibling configuration repository at
`bootstrap/pxe-boot/.env`.
Run `deploy-pxe-booter.ps1` to start the Compose service. The script resolves
the files relative to its own directory.
Review the service and network configuration before exposing a boot service.
