# Go style: Guide and Decisions

Source: https://google.github.io/styleguide/go/guide and https://google.github.io/styleguide/go/decisions
Fetched: 2026-11-29

This file is a distillation of two normative Google documents. The repo's own standards and tooling override it.

## Principles

- Rank code quality in this order: clarity, simplicity, concision, maintainability, consistency.
- Use the most standard tool that works. Order: core language construct, standard library, then a new dependency.

## Naming

- Use MixedCaps or mixedCaps. Never use underscores or `ALL_CAPS`. Local variables count as unexported.
- Avoid underscores in names. Exceptions: `Test`, `Benchmark`, `Example` functions, and generated or OS-interop code.
- Use short, all-lowercase package names without underscores (`tabwriter`). Exception: the `_test` suffix.
- Avoid package names such as `util`, `common`, `helper`, `model`, `testhelper`.
- Name constants by role, not by value. Use `MaxPacketSize`, not `MAX_PACKET_SIZE`, `kMax`, or `Twelve`.
- Give initialisms one case: `URL`, `url`, `ID`, `DB`, `xmlAPI`. Never `Url` or `Id`.
- Avoid the `Get` prefix on functions and methods. Use `Counts`, not `GetCounts`.
- Use `Compute` or `Fetch` when the call is slow or can fail.
- Make name length proportional to scope size. Make it inversely proportional to use count.
- Name a local variable for what it holds, not where it came from.
- Omit type words from variable names. Use `userCount`, not `numUsers`. Use `users`, not `userSlice`.
- Use short receiver names: one or two letters, an abbreviation of the type, the same for every method.
- Never use `this` or `self` as a receiver. Omit the receiver name if it is unused.
- Do not repeat the package name in exported symbols. Use `widget.New`, not `widget.NewWidget`.
- Use `New` as the constructor name when a package exports one type named after the package.

## Doc comments

- Write a doc comment on every top-level exported name.
- Also write one on unexported types and functions with unobvious behavior.
- Write full sentences. Begin with the name of the described object.

## Imports

- Avoid renaming imports. Rename only to avoid a collision, to remove underscores, or to fix an uninformative name.
- Use the same local name for the same package everywhere.
- Rename generated proto packages with a `pb` suffix, for example `foopb`. Use `grpc` for gRPC stubs.
- Group imports in this order, separated by blank lines:
  1. Standard library.
  2. Other project and vendored packages.
  3. Protocol Buffer imports.
  4. Side-effect imports (`import _`).
- Use blank imports only in `main` packages and in tests. Exceptions: `//go:embed` and the `nogo` checker.
- Never use dot imports (`import .`).

## Errors

- Return `error` as the last result. Return `error`, not a concrete error type, from exported functions.
  A nil concrete pointer wrapped in an interface is non-nil.
- Treat all non-error results as unspecified when `error` is non-nil. Return zero values by convention.
- Write error strings in lower case, without final punctuation. Exceptions: proper nouns, acronyms, exported names.
- Handle every error or return it. Do not discard with `_` unless the call never fails.
  Add a comment that says why the discard is safe.
- Do not use in-band errors (`-1`, `""`, `nil`). Return `(value, ok bool)` or `(value, error)`.
- Handle the error first and return early. Do not put normal code in an `else` after a terminal `if`.
- Avoid the `if x, err := f(); err != nil` form when `x` is used over many lines. Declare `x` first.
- Do not use `panic` for normal error handling.
- In `main` and init code, consider `log.Exit` for fatal setup errors. A stack trace does not help there.
- Use `MustXYZ` names only for helpers that stop the program or test. Call them at startup or in tests.

## Language

- Name fields in struct literals for types from other packages.
- Omit zero-value fields in literals when clarity stays. In table tests, omit fields unrelated to the case.
- Declare empty local slices with `var t []string`, not `[]string{}`.
- Do not make APIs that distinguish nil from empty slices. Test emptiness with `len(s) == 0`.
- Do not wrap an `if` condition, `for` clause, or `switch` case list across lines.
  Extract local variables instead.
- Keep a function signature on one line. Use an option struct to shorten call sites.
- Avoid inline comments on single call arguments. Use an option struct or document the function.
- Put the variable on the left in comparisons: `result == "foo"`.
- Do not copy a value whose methods have pointer receivers. Never copy `sync.Mutex` or `bytes.Buffer`.
- Take and return pointers for types with fields that must not be copied.
- Do not pass pointers to save bytes (`*string`, `*io.Reader`). Pass the value.
- Do not end `switch` cases with a bare `break`. It is redundant.
- Use a labeled `break` to leave a `for` loop from inside a `switch`.
- Use a type definition (`type T1 T2`) for a new type. Use aliases (`type T1 = T2`) only for package migration.
- Use `%q` for strings in messages for humans. An empty string then shows as `""`.
- Do not use `math/rand` for keys. Use `crypto/rand`.

## Receiver type

- When in doubt, use a pointer receiver.
- Use a pointer receiver if the method mutates the receiver.
- Use a pointer receiver if the struct holds `sync.Mutex` or other non-copyable fields.
- Use a pointer receiver for large structs, or structs that may grow.
- Use a value receiver for maps, functions, channels, slices (when not resliced), and small plain-data types.
- Make all methods of a type either pointer methods or value methods.

## Named results

- Name results only when it clarifies the API.
  Examples: two results of the same type, or `(ctx Context, cancel func())`.
- Do not name results only to enable naked returns or to skip a variable declaration.
- Use naked returns only in small functions.
- Name a result when a deferred closure must change it.

## Interfaces and generics

- Do not create an interface before a real need exists. Do not name interfaces after patterns like "service".
- Do not wrap RPC clients in new interfaces for testing. Use real transports.
- Do not export test doubles or test-only back doors. Test through the public API of the real implementation.
- Let the consumer define the interface. Include only the methods it uses.
- Let the producer export the interface only when the interface is the product, for example `io.Writer`.
- Keep interfaces small. Keep internal interfaces unexported.
- Accept interfaces. Return concrete types. Returning an interface is fine for `error` and for factory or strategy patterns.
- Use generics only when they meet a real requirement. Prefer slices, maps, and interfaces first.
- Do not use generics to build DSLs or error-handling frameworks.

## Concurrency and context

- Make goroutine exit clear. Use `context.Context` or `sync.WaitGroup`. Avoid bare `go process(item)`.
- Never send on a channel that may be closed. Goroutines blocked on channels leak.
- Prefer synchronous functions. The caller can add concurrency. Removing it is hard.
- Pass `context.Context` as the first parameter.
- Exceptions: HTTP handlers (`req.Context()`), streaming RPC methods, and tests (`t.Context()`).
- Take the context from the caller. Use `context.Background()` only in entry points such as `main` and `init`.
- In cleanup functions, use `context.Background()` or `context.WithoutCancel`. The test context is already canceled.
- Do not store a context in a struct. Pass it to each method.
- Do not create custom context types. There are no exceptions.

## Flags

- Define flags only in `package main`. Libraries must not register flags.

## Testing

- Use only package `testing`. Do not use assertion libraries or third-party test frameworks.
- Do not write assertion helpers that combine checks and failure messages.
  Return a value or error and let the test call `t.Error`.
- Fail with `YourFunc(%v) = %v, want %v`. Name the function. Show the input. Put got before want.
- Compare whole structs with `cmp.Equal` or `cmp.Diff`. Do not compare field by field.
- Do not use `reflect.DeepEqual` in new code.
- Print diffs for large values. State the direction in the message, for example `(-want +got)`.
- Do not compare unstable output such as `json.Marshal` strings. Compare parsed values.
- Do not check error type by string. Use `errors.Is`, or test only for non-nil.
- Use `t.Error` to keep going. Use `t.Fatal` only when later checks are meaningless.
- Use `t.Helper()` in test helpers. Put `t` after `ctx` and before other parameters.
- Use table-driven tests when cases share logic. Write separate test functions when logic differs.
- Do not hide per-row conditional logic in the table loop.
- Identify table rows by name or input. Never by index.
- Make subtests independent. Make subtest names readable, with no spaces or slashes.
- Use the `_test` package suffix for black-box tests and for circular dependency cases.
