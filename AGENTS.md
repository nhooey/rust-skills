# rust-skills

Agent skills for writing Rust, packaged as a Nix flake.
Each skill is a directory `skills/<name>/` with a `SKILL.md` and its own sub-flake, built by agent-skills-nix; `source.nix` states the owner its package keys carry.

## Build and test

Project AI skills are declared in `.agents/skills.yaml` (`skill-collections` from `github:nhooey/agent-skills-nixpkgs`) and reconciled with `nix run github:nhooey/agent-skills-nix#reconcile`.
Enter the dev shell with `nix develop`, and run `menu` to list its commands:

- `check`: builds every skill package and the aggregate, runs `checks/preferences-section-test.sh` on each skill's "Your preferences" line, and fails on any file `fmt` would change.
- `fmt`: formats every file, nixfmt over `.nix` and prettier over Markdown and YAML.
- `update-flake`: updates the flake inputs and rewrites `flake.lock`.
