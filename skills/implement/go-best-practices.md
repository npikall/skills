# Go style: Best Practices

Source: https://google.github.io/styleguide/go/best-practices
Fetched: 2026-11-29

This file is a distillation of a non-normative Google document. The repo's own standards and tooling override it.

## Function and method names

- Omit what the call site already shows. Do not repeat the package, receiver, parameter, or result names or types.
  Use `yamlconfig.Parse`, not `yamlconfig.ParseYAMLConfig`.
- Use `Override(dest, source)`, not `OverrideFirstWithSecond`. Use `Transform`, not `TransformToJSON`.
- Give noun-like names to functions that return a value (`JobName`). Avoid `Get`.
- Give verb-like names to functions that do something (`WriteDetail`).
- Put the type at the end of the name when functions differ only by type: `ParseInt`, `ParseInt64`.

## Test doubles and helper packages

- Name a helper package by adding `test` to the package name: `creditcardtest`.
- Name a single double `Stub`. Do not use `StubService` or `StubCreditCardService`.
- Name doubles by behavior when there are several: `AlwaysCharges`, `AlwaysDeclines`.
- Name doubles by type (`StubService`, `StubStoredValue`) when the package has several types to double.
- Prefix a double variable in tests to tell it from production types: `spyCC`.

## Shadowing

- Use `=` and not `:=` inside a new scope when you must change an outer variable.
  Example: `ctx, cancel = context.WithTimeout(ctx, d)` inside an `if`. With `:=`, the outer `ctx` stays unchanged.
- Avoid variable names that equal standard package names, except in very small scopes. `url := ...` hides `net/url`.

## Packages

- Name a package for what it provides. Avoid `util`, `helper`, `common`.
- Think of the call site: `spannertest.NewDatabaseFromFile(...)`, not `test.NewDatabaseFromFile(...)`.
- Combine packages if a user must import both to use either.
- Split a package only when a part is conceptually distinct and can stand alone.
- Avoid files with thousands of lines. Avoid many tiny files. Do not use a "one type, one file" rule.
- Group related code by file. Keep files focused so a maintainer can find things.

## Imports

- Name proto imports with a `pb` suffix (`go_proto_library`) or a `grpc` suffix (`go_grpc_library`).
- Avoid very short names such as `xpb` or `pb` in new code.

## Error handling

- Handle each error with a deliberate choice. Check that the current function is the best place to handle it.
- Use `errgroup` when only the first error of related operations matters.
- Give errors structure if callers must tell conditions apart. Use sentinel values, `errors.Is`, `errors.As`, or typed errors.
- Never distinguish errors by their string form.
- Put extra data for callers in a struct field, as `os.PathError` does with `Path`.
- Do not repeat information the underlying error already has. `os` errors already include the file path.
- Do not annotate an error only to say it failed. Return `err` as is.
- Write wrap messages as the action that failed, with context. Example: `load certificate: %v`.
- Avoid stop words like "failed to", "couldn't", "unable to". They build chains like `failed to X: failed to Y`.
- Make it clear which step failed when one function does several actions.
- Use `%v` to add context or to make a new, independent error. This hides the original error from callers.
- Use `%v` at system boundaries (RPC, IPC, storage). Translate domain errors into canonical codes there.
- Use `%w` to add context and keep the original error for `errors.Is` and `errors.As`.
- Use `%w` only for errors the package documents and tests as part of its contract.
- Place `%w` at the end: `fmt.Errorf("context: %w", err)`. The text then matches the chain order.
- Place `%w` at the start when wrapping a sentinel error that names the category: `%w: invalid header`.
- Do not both log and return an error. Let the caller choose to log, retry, or stop.
- Use `log.Error` sparingly. It flushes and costs more. Use it only for actionable messages.
- Use `log.V(n)` for verbose logs. Guard expensive arguments with `if log.V(2) { ... }`.
- Return initialization errors (flags, config) up to `main`. Call `log.Exit` with a message that says how to fix it.
- Libraries must prefer returning an error to aborting the program.
- Use `log.Fatal` for invariant violations that corrupt state. `panic` is not reliable there because defers may deadlock.
- Do not recover panics to avoid crashes. Recovery can spread corrupted state.
- Panic is acceptable for API misuse that review finds, and for unreachable code after `log.Fatal`.
- Panic is acceptable inside a package if a top-level `recover` turns it into an error before the API boundary.
  Re-panic any panic that the code did not raise itself.
- Do not call log functions before flags are parsed. In `init` or `Must` functions, `panic` is fine.

## Variable declarations

- Use `:=` for new variables with a non-zero value. Do not use `var i = 42`.
- Use `var` with the zero value for empty values: `var coords Point`, `var primes []int`.
- Use `var` zero values as targets for unmarshalling: `var coords Point; json.Unmarshal(data, &coords)`.
- Use a composite literal when you know the initial elements.
- Use `new(T)` or `&T{}` for a pointer to a zero value. `new` hints that a literal would not work.
- Declare non-copyable fields (`sync.Mutex`) as values. Then pass the containing type by pointer.
- Declare a returned composite, or a proto message, as a pointer from the start.
- Initialize a map before you write to it. Reads from a nil map are fine.
- Add size hints only with measured need or a known size. Over-allocation wastes memory.

## Functions and APIs

- Specify channel direction (`<-chan int`) where possible. It prevents a double close and shows ownership.
- Do not let signatures grow long. Split a highly configurable function into simpler ones.
- Use an option struct for many arguments. Pass it last. Never put `context.Context` in it.
- Use an option struct when all callers set some options, or when options are shared between functions.
- Use variadic options when most callers set none, options are many, rare, or can fail, or others may add options.
- Variadic options take arguments. Use `rpc.FailFast(enable bool)`, not `rpc.EnableFailFast()`.
- Apply options in order. The last value wins.

## Tests

- Leave pass/fail decisions in the `Test` function. Do not use assertion helpers.
- Test helpers may do setup and cleanup. Their failures mean the environment failed.
- For shared validation, choose one of these in order of preference:
  1. Inline the logic in the `Test` function.
  2. Use a table-driven test with the logic inline in the loop.
  3. Write a validator that returns an `error`. Let the test decide how to fail.
- Make comparison helpers like `cmp.Option` values. Do not pass `*testing.T` to them.
- Use `t.Fatal` when setup fails, or when later checks are meaningless.
- In a table test without `t.Run`, use `t.Error` and `continue`. With `t.Run`, use `t.Fatal`.
- Call `t.Fatal` and `t.FailNow` only from the goroutine that runs the test. In other goroutines, use `t.Error` and return.
- `t.Parallel` does not make `t.Fatal` safe in other goroutines.
- Let test helpers call `t.Fatal` on setup failure. Include a clear message that says what failed.
- Call `t.Helper()` in helpers that fail the test. Skip it in helpers that cannot fail, and drop their `t` parameter.
- Use field names in table struct literals. This matters for long tables and adjacent fields of the same type.
- Scope setup to the tests that need it. Do not load data in `init`. Users must be able to run one test alone.
- Use `sync.Once` for expensive shared setup only if it needs no teardown and only some tests use it.
- Use a custom `TestMain` only if all tests need setup with teardown. Do the work in a `runMain` function so defers run.
- Make test cases hermetic. Reset any global state a test changes.
- Use the real transport (HTTP or RPC client) with a test double server. Do not hand-write a client.
- Offer acceptance tests as `<pkg>test` functions that take the implementation and return an `error`.
  Do not call `t.Fatal` there except for setup failure.

## Strings

- Use `+` for a few strings.
- Use `fmt.Sprintf` for formatted strings. Use `fmt.Fprintf` when the target is an `io.Writer`.
- Use `strings.Builder` to build a string piece by piece. `+` and `Sprintf` take quadratic time in a loop.

## Global state

- Do not make libraries depend on package-level state. Do not export variables that change behavior for all clients.
- Let clients create instances (`sidecar.New()`) and pass them as explicit dependencies.
- Treat these as global state: top-level variables, global service locators, callback registries, singleton clients.
- Global state is unsafe when independent code or tests interact through it.
- Global state is unsafe when users swap it for test doubles, or must think about `init` order.
- Global state is safe when it is logically constant, is stateless to observers, or stays inside the process.
- A default instance is acceptable only if the package also offers isolated instances.
  The package-level API must be a thin proxy, used by binaries and not libraries. It must document its invariants and offer a reset.

## Interfaces

- Avoid an interface until a real need exists. A "service" or "repository" does not need one.
- Reuse existing interfaces, such as generated RPC clients. Do not wrap them.
- Do not export a test double beside the real type. Test through the real implementation.
- Create an interface for multiple implementations, to break import cycles, or to narrow a large type to the methods one function uses.
- Treat an interface used to break a cycle as a sign of bad package structure. Check package size first.
- Keep an interface unexported if only one package uses it.
- Let the consumer define the interface with only the methods it uses.
- Let the producer export it when the interface is the product (`io.Writer`), or to avoid many duplicate copies.
- Keep interfaces small. Large interfaces make weak abstractions.
- Accept interfaces. Return concrete types.
- Return an interface to limit the API surface only when extra methods would break safety or block later changes.
- Return an interface when the function returns one of several types by runtime choice (factory, strategy, chaining).
