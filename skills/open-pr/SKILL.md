---
name: open-pr
description: Open a GitHub pull request for the pushed branch, with a short why, what changed and verification, and text-native visuals. Posts at once to a repo the user owns, and after approval to any other repo.
disable-model-invocation: true
---

# Open PR

Open a pull request that a reviewer understands at a glance: why the change
exists, what changed, and how it was verified. The user pushes. You draft, then you
post with `gh`.

Before you post, change nothing outside `.scratch/` and `.gitignore`.

## 1. Check the branch

Find the branch. In a git repo, it is the current branch. In a repo with a
`.jj` directory, use jj, and the branch is the bookmark from
`jj log -r 'heads(::@ & bookmarks())' --no-graph -T bookmarks`.

In a jj repo without a `.git` directory, `gh` cannot find the repo. Pass
`--repo <owner>/<name>` to every `gh` command, with the values from
`jj git remote list`. `gh repo view` takes `<owner>/<name>` as an argument
instead.

If the branch tip and its remote tip differ, or the remote has no such
branch, stop. Ask the user to push or sync it.

The user **owns** the repo when the owner in
`gh repo view --json owner --jq .owner.login` equals `gh api user --jq .login`.
Check the repo that receives the PR: for a fork, that is usually the parent.

The base is the repo default from `gh repo view --json defaultBranchRef`,
unless the user names another base.

Find an open PR with `gh pr list --head <branch> --state open --json number,url`.
If one exists, this run updates that PR instead of creating a new one.

## 2. Gather the material

- The commits and the diff between the base and the branch.
- The why: the conversation, a spec under `.scratch/`, or an issue. Find the
  issue number in the branch name, the commits or the conversation.
- The verification: each step that the conversation took to show that the
  change is correct, and its result. Note the commit it ran on. If the branch
  tip is a different commit, warn the user:
  `Verification ran on <old>, the branch tip is <new>.`
- A pull request template in `.github/`, `docs/` or the repo root. If one
  exists, fill it in place of the template below.

## 3. Draft

Write the title in Conventional Commits form, with the type and scope rules
from the `writing-commit-messages` skill.

Write the body in the style of the "Writing style" section of
`~/.claude/CLAUDE.md`. The body fits on one screen: about 250 words, not
counting the visuals.

```markdown
<why the change was made: the problem, 2-4 sentences, no heading>

Closes #<n>

## What changed

- <the approach, one bullet per idea>

<visual, if one earns its place>

## Verification

- <one step that was taken: what ran or what was checked, and what it showed>
```

Omit `Closes #<n>` when no issue exists.

The Verification section lets the reader follow how correctness was
established, for example "Ran `scripts/check.sh`: all tests pass" or "Opened
`/settings` in the browser: the new field saves". List only steps that ran.
When none ran, omit the section, heading included.

### Visuals

Use text-native visuals only. GitHub renders them, and they need no upload.
Use at most two. Pick by what the change alters:

| The change alters                             | Visual                         |
| --------------------------------------------- | ------------------------------ |
| control flow, data flow, module structure     | a `mermaid` code block         |
| observable behavior: output, errors, defaults | a before/after table           |
| CLI or TUI output that a table cannot hold    | before and after code blocks   |

When the text alone is clear, the PR has no visual.

## 4. Post

The draft file is `.scratch/pr-<slug>.md`, where `<slug>` is the branch name
with `/` replaced by `-`.

1. Write the body to the draft file. Add `.scratch/` to `.gitignore` if it is
   not there.
2. If the user does not own the repo, show the title, the body and any
   verification warning. Wait for approval or changes. In an owned repo, continue at once.
3. Post:
   - New PR: `gh pr create --base <base> --head <branch> --title "<title>" --body-file .scratch/pr-<slug>.md`
   - Open PR: `gh pr edit <number> --title "<title>" --body-file .scratch/pr-<slug>.md`
4. Show the PR URL and any verification warning. Stop.

Set no labels, reviewers or assignees. Add `--draft` only when the user asks
for a draft PR.
