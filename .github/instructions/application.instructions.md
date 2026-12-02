---
applyTo: "apps/**"
---
# Application instructions
- Use declared runtime and package-manager versions. Commit lockfiles and use deterministic clean installs.
- Separate build-time from runtime configuration.
- Never expose server-side secrets in browser bundles or source.
- Validate untrusted input server-side and encode output for its context.
- Enforce authorization at API/resource boundaries, not only in the UI.
- Provide platform-appropriate readiness/health behaviour and graceful shutdown.
- Log correlation IDs; redact secrets and personal data.
- Add tests for changed behaviour and document database/API migrations.
- For containers, use a trusted minimal base, non-root user, image scanning and immutable tags/digests.
