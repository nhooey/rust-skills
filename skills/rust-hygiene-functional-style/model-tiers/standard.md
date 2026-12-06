---
tier: standard
min-era: 2024
---

# Standard-tier functional Rust reference

Extended combinator inventories and concrete examples for `rust-hygiene-functional-style`.

## Combinator reference by library tier

### Tier 1: `std` alone

- **Iterators:** `iter()`, `into_iter()`, `map`, `filter`, `filter_map`, `flat_map`, `fold`, `try_fold`, `scan`, `partition`, `chain`, `zip`, `enumerate`, `any`, `all`, `find`, `windows`, `chunks`, and `collect::<Result<Vec<_>, _>>()`.
- **Fallible and optional values:** `Result`, `Option`, `?`, `map`, `map_err`, `and_then`, `or_else`, `ok_or_else`, `transpose`, and `flatten`.
- **Immutable updates:** owned values, borrowed slices (`&[T]`, `&str`), `enum` sum types, newtypes, `BTreeMap`, `BTreeSet`, and struct update syntax (`Config { retries: 5, ..prev }`).

### Tier 2: `itertools` and `tap`

- **`itertools`:** `Itertools::chunk_by`, `into_group_map`, `into_grouping_map`, `unique`, `sorted_by_key`, `tuple_windows`, `intersperse`, `try_collect`, `process_results`, and `Either`.
- **`tap`:** `Pipe::pipe` for left-to-right pipelines (`value.pipe(parse).pipe(validate)`) and `Conv::conv` for explicit conversions inside a pipeline.
  Keep `tap_mut` out of the core.

### Tier 3: `im` or `rpds`

- **Persistent collections:** `im::HashMap`, `im::OrdMap`, `im::Vector`, and `im::OrdSet`, or `rpds::RedBlackTreeMap` and `rpds::Vector`.
- **Boundary conversion:** convert to and from `Vec` or `BTreeMap` at the shell edge.

## Effect trait boundary example

Reads take `&self` and state-changing acts take `&mut self`, so every signature shows whether it mutates external state.

```rust
pub trait Store {
    fn load(&self, key: &str) -> Result<Option<String>, StoreError>;
    fn save(&mut self, key: &str, value: &str) -> Result<(), StoreError>;
}
```

Unit tests pass an in-memory fake backed by a `BTreeMap` while production wires the real implementation in the shell.

## Workspace Clippy lints

Add these lints in `Cargo.toml` to enforce the core rules automatically alongside `#![forbid(unsafe_code)]`.

```toml
[lints.rust]
unsafe_code = "forbid"

[lints.clippy]
unwrap_used = "deny"
expect_used = "deny"
panic = "deny"
wildcard_enum_match_arm = "deny"
```
