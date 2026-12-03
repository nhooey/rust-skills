# rust-skills

Agent skills for writing Rust, packaged as a Nix flake.

Each skill is a self-contained directory `skills/<name>/` with a `SKILL.md` that an agent loads on demand.
Skills are built by [`agent-skill-flake`](https://github.com/nhooey/agent-skill-flake).

## Skills

| Skill                                                                            | What it does                                                                                                                                                                                                |
| -------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [`rust-hygiene-functional-style`](skills/rust-hygiene-functional-style/SKILL.md) | Pure functional Rust: pure functions over immutable values, effects behind a thin shell or trait boundary, at a library tier set in the preferences: `std` alone, then `itertools`/`tap`, then `im`/`rpds`. |

## Install

```bash
# Preview what installing every skill would change, without writing anything
nix run github:nhooey/rust-skills#preview

# Install all skills into the agent's skill directory
nix run github:nhooey/rust-skills#install
```

Package outputs:

- `agent-skills-nhooey-rust-all` — the aggregate of every skill (also `default`)
- `agent-skill-nhooey-rust-hygiene-functional-style`

## Development

Run `nix develop` to enter the dev shell, then `menu` to list its commands: `check` builds every skill, runs each skill's "Your preferences" line through a symlinked skill folder and fails on any unformatted file, `fmt` formats the tree, and `update-flake` updates the flake inputs.
