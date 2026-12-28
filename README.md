# Skills

My personal Claude Code skills, adapted from the upstream sources below. This
repo owns them. There is no automatic sync with upstream.

## Workflow

In a jj repo the agent describes its work, and commits only a series of more
than one commit. In a git repo I commit myself. I always push myself.

```
idea
  │
  ▼
/grill-me ─────────── or ─────────── /grill-with-docs
  │ (grilling)                         │ (grilling + domain-modeling)
  │                                    │  writes CONTEXT.md, docs/adr/
  ▼                                    ▼
shared understanding of the goal
  │
  ├── short task ──────────────────────────────┐
  │                                            │
  ▼  longer task                               │
/to-spec    → .scratch/<slug>.md               │
  │                                            │
  ▼                                            │
/to-tickets → .scratch/<slug>/issues/NN-*.md   │
  │           (optional: GitHub issues)        │
  ▼                                            ▼
/implement  (agree on acceptance criteria before any code)
  │
  ▼
TDD at agreed seams  (codebase-design when needed)
  │
  ▼
no-comments → full suite, mutator → proof that it works
  │
  ▼
code-review (Standards axis + Spec axis)
  │
  ├── same mistake again? ──▶ /to-lint (mistake → lint rule, proof it fails)
  │
  ▼
writing-commit-messages → jj: agent describes, git: I commit
  │
  ▼
I push → /open-pr → PR on GitHub (I approve first if I do not own the repo)
```

## Installation

```
just install
```

This links the skills into `~/.claude`. It also links each file in `claude/`
(`CLAUDE.md`, `settings.json`, hooks) to the same path in `~/.claude`. Run `just` to see the
other commands.

## Sources

Some skills come from other repos and are adapted here:

- [`mattpocock/skills`](https://github.com/mattpocock/skills): Matt Pocock
- [`unclebob/ub-mode`](https://github.com/unclebob/ub-mode): Uncle Bob
- [`dietrichgebert/ponytail`](https://github.com/dietrichgebert/ponytail):
  dietrichgebert
- [`danyuchn/asd-ste100-skill`](https://github.com/danyuchn/asd-ste100-skill):
  danyuchn
- [`cursor/plugins`](https://github.com/cursor/plugins): Lauren Tan (poteto)

The other skills are my own. Licenses of imported skills are kept in their
folders.
