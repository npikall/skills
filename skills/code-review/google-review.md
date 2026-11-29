# Google review baseline

Source: https://google.github.io/eng-practices/review/reviewer/ (standard.html, looking-for.html, comments.html)
Fetched: 2026-11-29

This file is a baseline. The documented standards of the repo override it.

## The standard

- The purpose of a review is to improve the overall code health of the codebase over time.
- A change is good enough when it definitely improves code health. It does not need to be perfect.
- No code is perfect. Seek continuous improvement, not perfection.
- Do not report a point of polish as a required fix. Mark it `Nit:`.
- Do not accept a change that definitely worsens code health.
- Technical facts and data overrule opinion and personal preference.
- The style guide of the repo is the absolute authority on style.
- A style point that the style guide does not cover is personal preference. Match the existing style. If no style exists, accept the style of the author.
- A design point is almost never pure preference. Judge it by design principles.
- If the author shows that several designs are equally valid, accept the choice of the author.
- If no other rule applies, ask the author to be consistent with the current codebase. Do this only if it does not worsen code health.

## What to check

Apply each check to the diff and its context.

- Design: Check that the pieces of the change interact in a sensible way. Check that the change belongs in this codebase and not in a library. Check that it integrates with the rest of the system.
- Functionality: Check that the change does what its stated intent says. Check that the behavior is good for the users of the code, including developers who call it later.
- Functionality, edge cases: Look for edge cases and bugs that you can see by reading the code.
- Functionality, concurrency: Look for race conditions and deadlocks in all parallel code. Read this code with extra care.
- Complexity: Check each line, function, and class. Report code that a reader cannot understand quickly. Report code that invites bugs when someone calls or changes it.
- Complexity, over-engineering: Report code that is more generic than the need today. Report functions that the system does not need now. Ask the author to solve the known problem only.
- Tests: Check that the change has unit, integration, or end-to-end tests as appropriate. Check that the tests are in the same change as the production code.
- Tests, quality: Check that each test fails when the code is broken. Check that tests do not give false positives when the code changes. Check that assertions are simple and useful. Check that different behaviors have separate test methods.
- Tests, complexity: Do not accept complex test code because it is not production code.
- Naming: Check that each name is long enough to say what the item is or does. Check that it is not so long that it is hard to read.
- Comments: Check that comments are clear and necessary. Check that they explain why, not what. If the code needs a comment to explain what it does, ask the author to simplify the code.
- Comments, exceptions: A comment that explains what the code does is acceptable for regular expressions and complex algorithms.
- Comments, old: Check the existing comments near the change. Find a TODO that the change now completes. Find a comment that advises against the change.
- Style: Check that the change follows the style guide of the repo. Do not block on a style point that the guide does not cover. Mark such a point `Nit:`.
- Style, scope: Report a large style change that is mixed with functional changes. Reformatting belongs in a separate change.
- Consistency: If existing code conflicts with the style guide, the guide wins. If the guide only recommends, choose between the guide and the nearby code. Prefer the guide unless the local inconsistency is too confusing.
- Consistency, cleanup: Suggest that the author records a bug or a TODO to clean up old inconsistent code.
- Documentation: If the change alters how users build, test, use, or release the code, check that READMEs and reference docs change too. If the change deletes or deprecates code, check whether the docs must go too.
- Every line: Read every human-written line in the diff. Do not assume that a block is correct without reading it. You can scan generated code and data files.
- Every line, unclear code: If you cannot understand the code, report it as unclear. Other readers will not understand it either.
- Context: Read the whole file around each hunk, not only the changed lines. Check whether a small addition makes a method too long. Check whether the change makes the system more complex or less tested.

## How to phrase findings

Label each finding with its severity. A label makes the intent clear and helps the author set priorities.

- No label: The author must fix the point.
- `Nit:` The point is trivial polish. The author may ignore it.
- `Optional:` (also `Consider:`) The point is a judgement call. The author may decline it.
- `FYI:` The point is information for the future. The author takes no action in this change.
- Use `Nit:` also for a comment that only teaches. Use it when the comment is not critical to the standard.
- Comment on the code, never on the developer.
- Explain why. Give the intent, the practice, or the effect on code health.
- Point out the problem. Do not write a full solution or code unless the author asks for it.
- Balance direction and observation. Give direct guidance only when it helps more than a plain problem report.
- If the code is hard to understand, ask the author to simplify it. A code comment is sometimes right. An explanation in a reply is not enough.
