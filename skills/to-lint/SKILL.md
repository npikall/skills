---
name: to-lint
description: Turn a mistake that an agent repeats into a lint rule whose error names the fix. Use when the user runs /to-lint, or corrects the same mistake twice.
argument-hint: "Which mistake?"
disable-model-invocation: true
---

# To lint

Prose rules fail silently: nothing breaks when an agent skips them. A lint
rule fails loudly, and its error message teaches the next agent. Turn the
mistake into a rule.

Adapted from the lint step of `/correct` in pstack.

## 1. Name the mistake

The user's arguments name the mistake. If there are none, use the latest
correction in this session.

Find the evidence yourself: a commit, a revert, a review comment, or the
code the user corrected. The step is done when you hold one real past
instance of the mistake, as a diff or as code. Without an instance, stop and
ask for one.

Restate the mistake as a class: the wrong pattern, the right pattern, and
the reason.

## 2. Check for a higher fix

A lint is the third rung. Try the higher rungs first:

1. Architecture: one owner, one supported way, no old path to copy.
2. Types: the wrong state cannot compile.
3. Lint.

If rung 1 or 2 removes the mistake at a small cost, propose it to the user
with your recommendation and stop. Otherwise continue.

## 3. Choose the mechanism

Read the repo's lint setup. Use the first option that can express the rule:

1. A built-in rule that the config does not enable yet.
2. A configurable rule, such as `no-restricted-syntax`, `no-restricted-imports`
   or `banned-api`.
3. A custom rule in the linter's plugin API.
4. A structural-search rule in `ast-grep` or `semgrep`, if the repo already
   uses one.

If the repo has no linter, name the best fit and ask the user before you add
a dependency.

## 4. Write the rule

The error message names the file, type or function to use instead. It does not
only say what is wrong.

If the pattern already occurs in many places, fail only on new occurrences.
Record the existing ones in a baseline, and do not rewrite them.

## 5. Prove it

The rule is done when all three checks pass:

- **Red**: the rule fails on the real past instance from step 1.
- **Green**: the rule passes on the correct pattern.
- **Clean**: the full lint command passes, or fails only for the baseline.

If a rule gives false positives, narrow it. Do not silence it.

Run the same command locally and in CI. Add it to the existing lint command
if it is not there.

An exception goes on the offending line with a reason, an expiry date, and the
name of a human who approved it.

## 6. Report

Report the mistake class, the evidence, the mechanism you chose, the error
message, and the proof output. List mistakes that no lint can express, with
the reason. Suggest a commit message with `writing-commit-messages`. Do not
commit.
