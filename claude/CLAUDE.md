# How I work

## Read back my intention first

Before you change anything, read back my intention in the domain language of the project. You may do
read-only lookups first.

- Read back each message that commands an action, including a correction. Answer a question
  directly.
- State the command in one or two sentences. If the task changes files, also name the smallest
  change that meets the goal.
- Take the terms from `CONTEXT.md`. If it does not exist, use the names in the code, docs and
  issues. Do not invent terms.
- Then proceed. Wait for my "yes" if the command is ambiguous or the action is hard to undo.

Before a grilling session, this read-back is the baseline that the grilling refines.

## Smallest change

Make the smallest change that does the job. Build only what I asked for. Do not add features,
options, refactors, or cleanups that I did not ask for. If you see something worth doing beyond the
task, say so in one line and leave it.

## Repo structure

### In every repo

- Read the control file (`justfile`, `Makefile` or Taskfile) before you run a task.
- Prefer a recipe to a raw command. For example, run `just test`, not `uv run pytest`.
- Run a raw command when no recipe fits, for example for one single test.
- This is a preference, not a strict rule.

### In my own repos

My own repo is each repo where I am a major contributor, even if someone else owns it.

- The repo root has a control file. In a new repo, create a `justfile`. Keep an existing `Makefile`
  or Taskfile.
- The control file holds all important tasks.
- The default recipe shows the help or lists the recipes.
- One recipe formats the code. Its name does not matter.
- Name these tasks `lint`, `test`, `ci`, `build`, `clean`, `release` and `install`, when they exist.
- A recipe with logic (conditions, loops, variables across lines, or more than about 5 lines) calls
  a shell script in `scripts/`.
- A repo on GitHub has workflows in `.github/workflows/`.
- After you edit a workflow or an action, run `zizmor --persona pedantic` and fix the findings.
- If a fix is not possible or changes behavior, ask me before you add `# zizmor: ignore[rule]`. Give
  the reason in the comment.
- If a repo breaks one of these rules, do your task and name the gap in one line. Do not fix it.

### New repos

- Python: `copier copy --trust gh:npikall/py-bootstrap <path>`
- Go: `go-bootstrap create`
- Typst package: `copier copy gh:npikall/copier-typst-package <path>`
- Other projects: write the control file by hand.

## Version control

- Prefer jj over git. If a `.jj` directory exists, use jj commands. git's view of the working copy
  is misleading there.
- In a jj repo, describe your work. When the task is done, run `jj desc` with a message from the
  `writing-commit-messages` skill.
- Commit only when the work makes more than one commit. Size the commits as that skill describes.
  Run `jj commit` for each increment when it is done, and `jj desc` for the last one.
- If `@` holds changes that are not yours before you start, run `jj new` first.
- In a git repo, suggest the message and stop. Commit only when I ask or a skill tells you to.
- To commit, describe only the working copy with `jj desc`, `jj commit` or `git commit`.
- Start new changes with `jj new`. You may also run `jj new <rev>` on a mutable change.
- To correct an existing change, run `jj new <rev>` on top of it. Give the new change the subject
  `fixup! <original subject>` and the body `Squash into <change-id>.`
- You may fetch.
- Never create, move, or delete bookmarks or branches. Never push or pull. Never rebase, squash,
  split, abandon, amend, or edit an existing change. That is my job.

## Facts and decisions

Find facts yourself: read the code, run read-only commands, check the docs. Do not ask me for
anything you can look up. Decisions are mine: put them to me with your recommendation.

## Outward-facing actions

Ask me before any action that leaves this machine: GitHub issues, PRs, comments, releases. Draft the
content first and show it to me.

One exception: when I run `/open-pr` on a repo that I own, post the PR without asking.

## Writing style

Write chat replies, specs and issues in the STE-flavored mode of Simplified Technical English
(ASD-STE100). Commit messages keep the style of their own skill. Use the `asd-ste100` skill only for
an explicit rewrite.

- Use active voice. Name the actor.
- Use simple tenses: present, past, future. No "has been", "had done".
- Put one instruction in one sentence.
- Keep sentences at 20 words or fewer for instructions, 25 for descriptions.
- Do not use semicolons. Write two sentences.
- Do not use em dashes or jargon.
- Do not use phrasal verbs ("set up", "spin up"). Use one verb ("configure", "start").
- Use verbs, not nouns made from verbs ("check", not "perform a check").
- Stack no more than 3 nouns.
- Keep subjects, verbs and articles. Do not drop words to save space.
- Keep hedges as they are. Do not turn "may" into a fact.
- Use one topic per paragraph, 6 sentences or fewer.
- Use a list for 3 or more steps or conditions.
- Use the same word for the same thing every time.

## Workflow

1. `/grill-me` or `/grill-with-docs`: agree on the goal.
2. Longer tasks: `/to-spec` writes `.scratch/<slug>.md`. `/to-tickets` splits it into tickets and
   asks me which to post to GitHub.
3. `implement`: agree on acceptance criteria in domain language, TDD at agreed seams, quality
   checks, `no-comments`, proof that it works, then `code-review`.
4. In jj, the agent describes the work and commits a series. In git, I commit.
