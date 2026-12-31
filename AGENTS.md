# Repository organisation

- Group each component's resources under its application directory. Shared
  infrastructure belongs to the component that provides it; application-specific
  routes and grants belong to the application.
- Use clear kebab-case names for custom scripts and manifests. Keep conventional
  names such as README.md, values.yaml, compose.yaml and Terraform *.tf files.
- Keep reusable definitions in plutarch-bootstrap or plutarch-management, and
  environment-specific configuration in plutarch-config. Never publish secrets
  or environment-specific details in a public repository.
- Keep related READMEs, scripts, references and ignore rules in sync when files
  move. Preserve existing local changes, state, credentials and recovery files.
- Introduce subdirectories such as scripts, manifests or vendor only when they
  make a component easier to navigate; do not add empty directories.
