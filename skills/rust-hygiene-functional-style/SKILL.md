---
name: rust-hygiene-functional-style
description: "Write Rust in pure functional style. Pure domain functions over immutable values in a functional core, side effects only in a thin shell or behind an explicit trait boundary at the edges, algebraic data types that make illegal states unrepresentable, iterator pipelines over mutating loops, expressions over statements, and typed errors as values with no unwrap, expect or panic on runtime data. The user's preferences pick a tier of libraries: std alone, then itertools and tap added, then persistent collections (im or rpds) added; the skill says what each tier uses and what it rules out. Use when writing, rewriting or reviewing Rust code, libraries, binaries or tests."
---

# Pure functional Rust

_A program is a functional core of pure functions over immutable values, wrapped in a thin shell or trait boundary at the edges that performs input and output. The tier in the preferences says which crates the core may use._

## The rules, at every tier

- **Pure core, thin shell:** a function in the core takes values and returns a value.
  Reading files, the clock, environment variables, processes, random sources or the network, printing, writing and exiting happen only in the shell or behind an explicit effect trait at the edge.
  On an effect trait, reads take `&self` and acts take `&mut self`, so every signature shows whether it can change the world; production provides the real implementation and unit tests pass an in-memory fake.
- **Immutability by default:** bind with `let`, not `let mut`, and return fresh values instead of mutating arguments in place.
  Build updated records with struct update syntax (`Config { retries: 5, ..prev }`) and transform collections with pure iterator pipelines rather than loops that mutate accumulators.
  Avoid interior mutability (`RefCell`, `Cell`, `Mutex`, `RwLock`, `OnceLock`) and global mutable state (`static mut`) in the core.
- **Iterator pipelines over mutating loops:** use `iter()`, `into_iter()`, `map`, `filter`, `filter_map`, `flat_map`, `fold`, `try_fold`, `any`, `all`, `find`, `zip`, `enumerate` and `collect::<Result<Vec<_>, _>>()` instead of a `for` loop that pushes into a `mut Vec` or overwrites a local variable.
- **Make illegal states unrepresentable:** model domain states with algebraic data types (`enum` sum types, structs with private fields and validated constructors, and newtype wrappers over primitives).
  Match enums exhaustively without a catch-all `_` arm that silently swallows added variants.
- **Errors as values:** return `Result<T, E>` and `Option<T>` with typed domain error enums, and compose fallible steps with `?` and combinators (`map`, `and_then`, `map_err`, `ok_or_else`).
  Never call `unwrap()`, `expect()` or `panic!()` on runtime data; reserve panics for tests and unreachable invariants proven by construction.
- **No unsafe in the core:** place `#![forbid(unsafe_code)]` at the crate root unless an FFI boundary explicitly requires `unsafe`, and isolate any required `unsafe` in a dedicated edge module.
- **Expressions over statements:** write expression-oriented blocks, `match` expressions and `if let` expressions that yield values directly, rather than declaring a mutable variable and assigning to it across branches.
- **Small composable functions:** keep each function focused on one transformation, named for what it computes.
  Extract long closures inside iterator pipelines into named functions or methods on domain types.
- **Deterministic collections:** prefer `BTreeMap` and `BTreeSet` over `HashMap` and `HashSet` in the core when iteration order affects output, tests or serialization.
- **Well-known crates over hand-rolled code:** use the tier's crates or a well-known parser and serializer for structured formats rather than hand-written regexes or ad-hoc string slicing.

## Tiers

The preferences name the tier.
Each tier adds to the one before; nothing outside the tier is imported in the core.

### Tier 1: `std` alone

- Zero extra crates in the core.
- Iterators: `map`, `filter`, `filter_map`, `flat_map`, `fold`, `try_fold`, `scan`, `partition`, `chain`, `zip`, `windows`, `chunks`, `collect::<Result<_, _>>()`.
- Fallible and optional values: `Result`, `Option`, `?`, `and_then`, `or_else`, `ok_or_else`, `transpose`, `flatten`.
- Data: owned values, borrowed slices (`&[T]`, `&str`), `enum` sum types, newtypes, `BTreeMap`, `BTreeSet`, and struct update syntax (`..prev`).
- Deep nested updates rebuild each level along the path; more than two levels deep is a sign a flatter domain type or focused helper method reads better.

### Tier 2: `itertools` and `tap` added

- `itertools`: `Itertools::chunk_by`, `into_group_map`, `into_grouping_map`, `unique`, `sorted_by_key`, `tuple_windows`, `intersperse`, `try_collect`, `process_results` and `Either`.
- `tap`: `Pipe::pipe` for left-to-right function pipelines (`value.pipe(parse).pipe(validate)`) and `Conv::conv` for explicit type conversions without breaking pipeline flow.
- Keep `tap`'s mutation helpers (`tap_mut`) out of the core.

### Tier 3: persistent data structures (`im` or `rpds`) added

- Structural sharing collections (`im::HashMap`, `im::OrdMap`, `im::Vector`, `im::OrdSet`, or `rpds::RedBlackTreeMap`, `rpds::Vector`) when the core repeatedly returns updated copies of large collections on a hot path.
- Choose one persistent crate per workspace, never both.
- Convert to and from standard `Vec` or `BTreeMap` at the shell boundary so serialization and public APIs stay idiomatic.

## Checks and enforcement

- **Tests test the core directly:** pure functions take values and return values, needing no temporary directories, patched clocks or environment mutation.
  Test the shell against an in-memory fake of the edge trait, and keep integration tests that touch the filesystem or subprocesses in `tests/`.
- **Let the compiler and Clippy enforce it:** enable `#![forbid(unsafe_code)]`, run `cargo clippy --all-targets -- --deny warnings`, and turn on `clippy::unwrap_used`, `clippy::expect_used`, `clippy::panic` and `clippy::wildcard_enum_match_arm` in the crate or workspace lints.
- **Reviewing:** flag every `let mut` that can be an iterator pipeline or expression, every interior-mutability or global-state type in the core, every I/O call outside the shell or effect trait, every `unwrap()`/`expect()`/`panic!()` on runtime data, every catch-all `_` on a domain enum, and every crate import beyond the tier.

## Your preferences

!`cat "$(dirname "${CLAUDE_SKILL_DIR}")/rust-hygiene-functional-style.preferences.md" "${CLAUDE_PROJECT_DIR}/.agents/skills/rust-hygiene-functional-style.preferences.md" 2>/dev/null || true`

If your agent doesn't run the line above, read these files yourself if they exist: `rust-hygiene-functional-style.preferences.md` next to this skill's folder, then `.agents/skills/rust-hygiene-functional-style.preferences.md` in the project.
A project's file overrides the user's, and the user's overrides this skill's defaults.

The keys this skill reads, with its own defaults:

```markdown
- Tier: 1
```

`Tier` is `1` (`std` alone), `2` (`itertools` and `tap` added) or `3` (`im` or `rpds` persistent collections added).

## When to apply

- Writing or rewriting Rust: a binary, a library, a workspace crate, a test.
- Reviewing a Rust change or designing a crate's module boundary.

## Related skills

When one of these applies and it's in your skill listing, load it without asking.
If it isn't in your listing, tell the user which skill is missing and ask whether to install it from the same collection this skill came from; don't apply it from memory.

- `coding-agent-skill-references`: the preferences files this skill reads, and where a user's choice goes.
- `design-hygiene-parsers-over-regular-expressions`: the parser to use for a structured format instead of a hand-written one.
