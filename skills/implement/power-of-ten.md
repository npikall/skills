# Power of Ten

Source: https://spinroot.com/gerard/pdf/P10.pdf (Gerard J. Holzmann, NASA/JPL)
Fetched: 2026-12-10

These rules make code reliable and easy to check by tools. They are adapted
from the paper, which targets safety-critical C. The numbers are those of the
paper. Rules 3, 8 and 9 (memory allocation, preprocessor, pointers) are
specific to C and are left out.

The rules apply to the code you write or change, in every language. The
documented standards of the repo override them.

## 1. Simple control flow

Use plain branches, loops and early returns. Replace direct and indirect
recursion with a loop. Do not use `goto` or non-local jumps (`longjmp`).

## 2. Bounded loops

Give every loop an upper bound that a reader can verify from the code.
Iteration over a finite collection has one. A retry, a poll, a pagination or a
walk along links needs an explicit maximum, and returns an error when it
reaches that maximum.

A loop that must run forever, such as a server loop, needs an obvious reason
why it cannot end by accident.

## 4. Short functions

Keep each function at 60 lines or fewer.

## 5. Assert invariants

Where types cannot rule out a bad state, assert the precondition,
postcondition or loop invariant that matters. An assertion has no side
effects, and it can fail in a buggy program. When it fails, the code takes an
explicit action: it returns an error or stops.

Expected failures, such as bad user input, get normal error handling.

## 6. Smallest scope

Declare each variable in the smallest scope that works, close to its first
use. Give each variable one purpose.

## 7. Check returns and inputs

Check or propagate every return value and error. To ignore one, discard it
explicitly (`_ =`, `let _ =`, `(void)`), so that the reader sees a decision.

Check parameters where data enters the system. Inside, trust it.

## 10. Zero warnings

Run the compiler and a static analyzer on your code at their strictest
setting, for example `cargo clippy -- -W clippy::pedantic`, `staticcheck`,
`ruff check` or `-Wall -Wextra -Wpedantic`. Your change adds no warning.
Rewrite code that confuses the tool instead of suppressing the warning.
