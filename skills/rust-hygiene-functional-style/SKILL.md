---
name: rust-hygiene-functional-style
description: Write, rewrite, or review Rust code, crates, binaries, or tests in pure functional style.
---

# Pure functional Rust

_A program is a functional core of pure functions over immutable values, wrapped in a thin shell or trait boundary at the edges that performs input and output._
_The tier in the preferences says which crates the core may use._

## Core rules

- **Pure core, thin shell:** keep I/O, clock, environment, process, random, network, and exit calls in the shell or behind an explicit effect trait at the edge.
  On an effect trait, reads take `&self` and acts take `&mut self`; production provides the real implementation and unit tests pass an in-memory fake.
- **Immutability by default:** bind with `let` rather than `let mut`, return fresh values (struct update `..prev`, iterator pipelines over mutating loops), and forbid interior mutability (`RefCell`, `Cell`, `Mutex`, `RwLock`, `OnceLock`) and `static mut` in the core.
- **Exhaustive ADTs:** model domain states with `enum` sum types, newtypes, and structs with private fields and validated constructors.
  Match domain enums exhaustively without a catch-all `_` arm that silently swallows added variants.
- **Typed errors as values:** return `Result<T, E>` or `Option<T>` with typed domain error enums.
  Never call `unwrap()`, `expect()`, or `panic!()` on runtime data; reserve panics for tests and unreachable invariants proven by construction.
- **No `unsafe` in the core:** place `#![forbid(unsafe_code)]` at the crate root unless an FFI boundary requires `unsafe`, and isolate any required `unsafe` in a dedicated edge module.
- **Expressions and small functions:** yield values directly from expressions rather than assigning to a `mut` local across branches, and extract long iterator closures into named functions or domain methods.
- **Deterministic collections:** prefer `BTreeMap` and `BTreeSet` over `HashMap` and `HashSet` in the core when iteration order affects output, tests, or serialization.
- **Well-known crates over hand-rolled code:** use the active tier's crates or an established parser and serializer for structured formats rather than hand-written regexes or ad-hoc string slicing.

## Library tiers

The preferences select the tier.
Each tier adds to the one before; import nothing outside the active tier in the core.

- **Tier 1 (`std` alone):** zero extra crates in the core.
  Deep nested updates beyond two levels signal that a flatter domain type or focused helper method reads better.
- **Tier 2 (`itertools` and `tap`):** allow `itertools` combinators and `tap`'s `Pipe::pipe` and `Conv::conv` for left-to-right pipelines.
  Keep `tap`'s mutation helpers (`tap_mut`) out of the core.
- **Tier 3 (`im` or `rpds`):** allow persistent structural-sharing collections when the core repeatedly returns updated copies of large collections on a hot path.
  Choose one persistent crate per workspace, never both, and convert to `Vec` or `BTreeMap` at the shell boundary so public APIs and serialization stay idiomatic.

See [model-tiers/standard.md](model-tiers/standard.md) for combinator inventories, effect-trait examples, and `Cargo.toml` lint configuration.

## Checks and enforcement

- **Tests:** test core functions directly with values (no temporary directories, patched clocks, or environment mutation), test the shell against an in-memory fake of the edge trait, and keep filesystem or subprocess integration tests in `tests/`.
- **Compiler and Clippy:** enable `#![forbid(unsafe_code)]`, run `cargo clippy --all-targets -- --deny warnings`, and enable `clippy::unwrap_used`, `clippy::expect_used`, `clippy::panic`, and `clippy::wildcard_enum_match_arm` in workspace or crate lints.
- **Reviewing:** flag every `let mut` replaceable by an iterator pipeline or expression, every interior-mutability or global-state type in the core, every I/O call outside the shell or effect trait, every runtime `unwrap()`/`expect()`/`panic!()`, every catch-all `_` on a domain enum, and every crate import beyond the configured tier.

## Your preferences

!`cat "$(dirname "${CLAUDE_SKILL_DIR}")/rust-hygiene-functional-style.preferences.md" "${CLAUDE_PROJECT_DIR}/.agents/skills/rust-hygiene-functional-style.preferences.md" 2>/dev/null || true`

If your agent doesn't run the line above, read these files yourself if they exist: `rust-hygiene-functional-style.preferences.md` next to this skill's folder, then `.agents/skills/rust-hygiene-functional-style.preferences.md` in the project.
A project's file overrides the user's, and the user's overrides this skill's defaults.

The keys this skill reads, with its own defaults:

```markdown
- Tier: 1
```

`Tier` is `1` (`std` alone), `2` (`itertools` and `tap` added), or `3` (`im` or `rpds` persistent collections added).

## Related skills

When one of these applies and it's in your skill listing, load it without asking.
If it isn't in your listing, tell the user which skill is missing and ask whether to install it from the same collection this skill came from; don't apply it from memory.

- `coding-agent-workflows`: the preferences files this skill reads, and where a user's choice goes.
- `design-hygiene`: the parser to use for a structured format instead of a hand-written one.
