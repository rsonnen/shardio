# shardio

Sharded ZIP archives plus a Parquet index for many-small-blob workloads. Design summary: `docs/design.md`; usage: `README.md`.

## Commands

Use the make targets (`make help` lists them): `make install`, `make all` (format-check, lint, typecheck, test), `make test-slow`, `make audit`, `make build`. Releases are cut by pushing a `v*` tag (README, Releasing); nothing publishes from a workstation.

## Rules

- The library stays domain-agnostic. It stores opaque bytes with caller-supplied metadata; no example, name, or test may assume what the blobs are.
- Strict typing: `mypy --strict` is the gate. Annotate everything; a suppression needs a one-line justification.
- No skipped tests. Slow tests are deselected by marker (`make test-slow`), never skipped.
- This is a public project, so unlike internal repos it uses pull requests: `main` takes changes only through PRs that pass CI (enforced by a ruleset), and Dependabot opens the dependency PRs.
- PyPI publishing uses trusted publishing from `release.yml`; there is no PyPI token anywhere, and none goes in the tree.
