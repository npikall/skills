# Rust style rules

Source: https://google.github.io/styleguide/rustguide.html
Fetched: 2026-11-29

This file is a distillation, and the repo's own standards and tooling override it.
The source tags some rules as project-specific. This file drops all tagged rules.

Library code is code for other projects. API design rules bind library code.
Application code solves one specific problem. For it, API rules are a strong recommendation.
In application code, prefer simple and direct code. Do not generalize early.

## Code organization

- Name a leaf module and its file after its primary item. Item `Foo` goes in `mod foo` and `foo.rs`.
- Put only module declarations and re-exports in non-leaf modules. Put no API code there.
- Do not use glob imports. Allowed: `use super::*` in inline test modules, `use Enum::*` in enum code, `pub use sub::*` in non-leaf modules.
- Do not define preludes.
- Import from one module per `use` statement. Write `use foo::{Foo}; use foo::bar::{Bar, Baz};`, not `use foo::{Foo, bar::Bar};`.
- Import a trait inside the function body that needs it. Import it at module scope only if the file uses its methods widely.
- Import the module of a free function, then call `module::func()`. Write `mem::transmute(y)`, not `transmute(y)`.
- Import types and traits and use them unqualified. Write `Regex`, not `regex::Regex`.
- Qualify a type only when the name is ambiguous (`io::Error`). You may also rename it (`use std::io::Error as IoError`).

## Formatting

- Use `#[rustfmt::skip]` only for manual alignment (for example, a matrix) or generated code. Do not use it for personal style.

## Ownership and borrowing

- Prefer unique ownership and borrowing over `Rc` and `Arc`. Use them only when the borrow structure is unreasonably complex.
- Do not use `.clone()` to avoid borrowing. Clone only when you need a deep copy.
- Cloning an `Rc` or `Arc` is fine. It is not a deep copy.

## Function inputs and outputs

- Accept the most flexible reference for immutable input: `&T` not `&Box<T>`, `&[T]` not `&Vec<T>`, `&str` not `&String`, `Option<&T>` not `&Option<T>`.
- In library code, return an iterator (`impl Iterator`) instead of `Vec<T>`.
- Return `Vec<T>` when callers need an owned vector, need random indexing, or the function builds a new collection.
- Return `Vec<T>` in application code when it simplifies the code.
- In library code, accept `impl IntoIterator` when the function only iterates over its input.
- In application code, accept `&[T]` when it simplifies the code.
- In library code, accept `impl Into<T>` only when call-site ergonomics are paramount.
- Do not use `impl Into<T>` parameters in application code. They add generics cost.
- Use an `enum` parameter instead of `bool` when the meaning at the call site is unclear.
- If you use `bool`, add an inline comment at the call site to name it.

## Errors

- Use `Option` for simple failures with an obvious cause, such as `checked_add`.
- Use `Result` for recoverable failures where the caller needs the cause, such as I/O errors.
- Use `panic!` for bugs and violated invariants. The code must fix these. The caller does not handle them.
- Tests may use panics for assertions.
- Do not call `panic::catch_unwind`. It works only with `panic=unwind`.
- Allowed exception: `catch_unwind` as defense in depth, never relied on, in a codebase that already avoids panics.

## Types

- Use a newtype instead of a type alias when the type has different semantics, needs its own API, may change its inner type, or needs type safety (`Day`, `Month`, `Year`).
- Use named fields instead of tuples or multi-field tuple structs. `.0` and `.1` become unclear.
- Single-field tuple structs (newtypes) and very local tuples are fine.

## Traits

- In application code, add trait impls when needed. Low-level library code anticipates user needs.
- Implement the standard trait when a method matches its purpose. Write `impl FromStr for Foo`, not a custom `from_str`.
- Use `#[derive()]` instead of a manual impl when derive can express it.
- In libraries, accept generics (`T: Trait`, `impl Trait`) instead of `dyn Trait`. Use `dyn` when code size matters.
- Define a trait only for generics, for `impl Trait` or `dyn Trait` in signatures, or for an extension trait.
- Use an inherent `impl` for all other behavior. Do not use traits to organize code.
- Name an extension trait with the suffix `Ext` (`ForeignTypeExt`). It only adds methods to a foreign type. The owner of the type should own it.
- Error types: implement `Copy` when possible. It fails if the error holds a `String`.
- Implement `Copy` when the type will clearly stay `Copy`.
- Implement `Clone` for most types. Skip it for types that represent an external resource.
- Implement `Default` when the type has `new()` or a default state.
- Implement `PartialEq` before `Eq`. `Eq` requires reflexivity.
- Implement `PartialOrd` before `Ord`. `Ord` requires total ordering.
- Implement `Hash` and `Eq` for types likely to be map keys. Add `Ord` if the type has a clear total order.
- For a type with public fields, consider the traits that all subfields implement.
- Give a type with an important `From` impl an explicit `new()`, `new_from_foo()` or `from_foo()`.
- Implement `Default` for a public-field struct that serves as a bag of options.

## Concurrency

- Never read the inside of a poisoned mutex.

## Macros

- Prefer, in this order: plain Rust items, `macro_rules!`, other code generation, `proc_macro`.
- Macros hurt tooling, create language dialects, and make large changes harder.

## Naming

- Follow standard library method naming. Use the prefixes `as_`, `to_` and `into_` with the matching `self` convention.
- Give lifetimes descriptive names, especially type lifetimes.
- Single-letter lifetimes are fine for input-to-output links and local `for<'a>` bounds. Use at most two.
- Anonymous lifetimes (`'_`) are fine where they work.
- Use short generic parameter names related to the kind of thing. `T` and `U` are fine in unbound contexts like `Vec<T>`.
- Name constructors `new()`, or `new_with_foo()` if there are several. Use `try_new()` when the constructor returns `Result`.
- Name value conversions `from_foo()` with a matching `From` impl.
- Do not use abbreviations that outsiders do not know. Do not delete letters inside a word.
- Name accessors this way:
  - `foo()` returns `&T`, or `T` if `T: Copy`.
  - `foo_mut()` returns `&mut T`.
  - `take_foo()` clears the value and returns the old one.
  - `set_foo()` takes `T` by value.
  - `replace_foo()` sets the value and returns the old one.
  - `with_foo()` and `with_mut_foo()` take a closure.
- Use a closure accessor for values in `Mutex` or `RefCell`. It does not leak the guard type.

## Documentation

- Add doc comments to public APIs. The `missing_docs` lint can help.
- Document the panic cases of functions that can panic on malformed input.
- Document the invariants of unsafe functions and traits.
- Do not add a doc comment that only repeats the name of the item.
- You may omit docs on enum variants with self-explanatory names.

## Unsafe code

- Do not write unsafe code if safe code can do the job.
- Wrap unsafe code in a safe abstraction. Isolate it from business logic, ideally in a separate crate.
- Add a `SAFETY:` comment that explains why the code is correct.
- Justify the unsafe code. Say why safe code does not work. If the reason is performance, give benchmarks.

## Other features

- Do not use unstable features.
- Implement `is_empty()` when you implement `len()`.
- Treat `#[doc(hidden)]` items as private. Do not use them unless you own them.
- Mark a public function `const` only if you expect it to stay `const`. Removing `const` is a breaking change.
- Use operator overloads only for their mathematical or logical meaning. Do not use them as syntax sugar.
- Mark public enums `#[non_exhaustive]` when other teams use them. Skip it for fixed sets (`Red`, `Green`, `Blue`) and two-state enums.
- Mark public structs with public fields `#[non_exhaustive]` when other teams use them. Skip it if you want users to use `..Default::default()`.
- Use `#[must_use]` on functions whose caller cannot use them correctly without the result, including pure functions.
- Skip `#[must_use]` on functions that return a type already marked `#[must_use]`, such as `Result`.
- Use `#[must_use]` on error types and on types for lazy computations.
- Do not run code before `main()`. Do not use the `ctor` crate.

## Implementation

- Add explicit types so a reader can see the inferred types. Do this for `.into()`, `.parse()` and complex iterator chains.
- Put the type on the variable, not in a turbofish. If the compiler forces a turbofish, use `_`.
- Use pattern matching instead of check-then-unwrap. Write `if let Some(v) = opt`, not `if opt.is_some() { opt.unwrap() }`.
- Use `expect` instead of `unwrap` when a panic is necessary. The message documents the reason.
- When you match a `#[non_exhaustive]` enum, list the variants you handle. Put the others in the wildcard arm.
- If you care about only one variant, use `if let` or `let ... else`.
- Add a format string to `assert!` to say why it holds, or to log a value.
- Use the format string to show whether the client misused the API or the code has a bug.
- Do not use the format string to repeat the condition.
- Avoid long or complex iterator chains. Avoid `Iterator::for_each`. Use a `for` loop.
- Do not write a combinator chain in a `for` header. Assign it to a named variable first.
- Use combinators for short chains, or when they replace real logic (`any()`).
- Use `format!` or `write!` to join more than two strings. Write `format!("{a}{b}{c}")`, not `a + b + c`.
- Use `format!` instead of `str::replace` for substitution in a literal.
