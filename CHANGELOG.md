# Changelog

## [1.57.0] - 2026-11-29

## What's Changed

51 commits across four pull requests: 9 feat, 32 fix, 6 docs, 2 test, 1 refactor, 1 chore. No breaking changes. Every new flag is opt-in.

### Features

- **Delivery chain** (#461, CL-160): `/create-requirements --implement [--auto-approve] [--monitor]` hands a finished session on to `/implement`, then `/pr-review --auto-fix`, then optionally `/monitor-pr`. State lives in the session's `state.json` under `handoff`, written only by the new helper `plugin/shared/delivery-chain/chain-state.sh`. `--auto-approve` answers only three prompts (plan approval, Playwright scoping, target branch). Every flagged prompt is still asked. The chain never merges, never posts a review, never force-pushes and never sets a hook bypass. `/pr-review` and `/monitor-pr` gain a `--chain <id>` flag for this. See ADR 020.
- **pr-review** (#459, CL-161): `--auto-fix-minor` adds one final pass over the minor findings the panel verified, once a round would otherwise end clean. The next round reviews that commit.
- **skill-review** (#460): `--agent` reviews a plugin agent the same way it reviews a skill.

### Bug Fixes

- **agents** (#462, CL-123): fixes from the 2026-11-28 agent reviews. Callers can now set scope and output for the requirements agents. test-writer and playwright-engineer get a report-only mode. code-reviewer drops its unused Bash. security-auditor, security-requirements and database-analyst are tightened. archivist prints the resolved KB path and stops echoing scan matches. refactorer can apply a fix its caller owns. `/implement` matches the architect and test-fixer contracts.
- **delivery-chain** (CL-160): every step after the first hand-off now requires a recorded hand-off pass. A bad report-only target branch is dropped rather than losing the result. A review that ended without a count reports "unknown" unpushed commits, not "none".
- **pr-review** (CL-161): a minors-only pass with an incomplete review now ends `needs-human`.

### Other Changes

- **models** (CL-123): Fable and Mythos 5.2 are now the current catalog IDs.
- Docs: ADR 020 (delivery chain), the agent reference synced with the review fixes, and the 2026-11-28 agent assessments.
- Tests: contract tests pin the chain wiring in all four skills and the `--auto-fix-minor` contract.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.56.0...v1.57.0

## [1.56.0] - 2026-11-28

## What's Changed

32 commits: 8 feat, 21 fix, 1 docs, 1 refactor, 1 merge. No breaking changes. All from CL-159 (`/refactor` skill fixes, #458).

### Features

- **refactor**: shared git-safety library for checkpoints, staging, rollback and the per-category commit loop — CL-159
- **refactor**: consented checkpoint commit and a recorded start commit — CL-159
- **refactor**: review the full diff from the start commit — CL-159
- **refactor**: batch Step 5 and Step B; the lead commits each category — CL-159
- **refactorer**: batch every category and honour the architect-reviewed marker — CL-159
- **refactor**: quality-gate script returns no-diff on an empty diff — CL-159
- **refactor**: a safe flag per finding and one severity scale — CL-159

### Bug Fixes

- **refactorer**: replace the stash with a clean-tree rule and staged categories — CL-159
- **refactor**: rollback never deletes ignored, plugin-owned or symlinked files — CL-159
- **refactor**: git reads ignore user settings that change their output (`diff.relative`, `status.showUntrackedFiles`, `GIT_*_PATHSPECS`) — CL-159
- **refactor**: refuse a records directory reached through a symlink inside the repository — CL-159
- **refactor**: precheck refuses any staged plugin-owned file, including renames out of one — CL-159
- **refactor**: gate challengers no longer judge their own dimension — CL-159
- **refactor**: permissions cover the skill's own commands — CL-159
- **hooks**: credential scan covers renamed and typechanged files, and runs from a subdirectory with `diff.relative` set — CL-159
- Further review, audit and CI fixes from seven review rounds on #458 — CL-159

### Other Changes

- **refactor**: load the classic gate and team mode only when used (refactor) — CL-159
- **refactor**: describe the checkpoint, batched commits and new challengers (docs) — CL-159

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.55.0...v1.56.0

## [1.55.0] - 2026-11-27

## What's Changed

21 commits: 3 feat, 12 fix, 1 docs, 1 test, 4 merges. No breaking changes.

### Features

- **review-plan**: offer the work-session plan when no plan text is given — CL-158
- **review-plan**: optional background text for the review panel — CL-158

### Bug Fixes

- **review-plan**: remove Step 2 temp files on every exit — CL-158
- **review-plan**: keep lookup fields in place when one is empty — CL-158
- **review-plan**: close gaps found in the manual end-to-end run — CL-158
- **review-plan**: address the pre-push security audit, QA panel and PR #455 review findings — CL-158

### Other Changes

- **review-plan**: run the session lookup fence on fixtures (test) — CL-158
- **skills**: add project-local `/skill-review` and its follow-up fixes (repository only, not shipped in the plugin) — #453, #456
- **brainstorm**: record the redaction hook bugs (docs) — #457

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.54.0...v1.55.0

## [1.54.0] - 2026-11-26

## What's Changed

10 commits: 4 feat, 3 fix, 2 test, 1 merge. No breaking changes. One change, CL-157 (#454): `/pr-review` now reviews a pull request in its own git worktree when the checkout is not at the PR head.

### Features

- **pr-review**: a plain remote review (`/pr-review <number>`) run from another branch, a detached HEAD, a same-name branch at a different commit, or for a fork PR now creates a worktree at the PR head without asking, announces its path, and reviews there, so reviewers read the PR's files instead of the local checkout's — CL-157
- **pr-review**: `--auto-fix` now works from any branch: it creates a worktree on a local branch named after the PR head (your own same-repository PR, through `origin` only), fixes, commits and pushes from there — CL-157
- **pr-review**: new helper `plugin/shared/pr-review/pr-worktree.sh` holds every worktree decision, creation, strip and cleanup step — CL-157
- **pr-review**: `report-path.sh` takes an optional, validated `PR_REVIEW_STATE_ROOT`, so reports and gate approvals stay in your own checkout and survive the worktree's removal — CL-157

### Safety

- Before the session enters a PR worktree, PR files Claude Code or the plugin would load as memory, settings or instructions are removed from it: `CLAUDE.md`, anything under `.claude/`, `.mcp.json`, and symlinks with an absolute or `..` target, matched ignoring case. Auto-fix on your own PR removes only `.claude/configuration.yml`, unless someone else has commits on the PR.
- Checkout runs with git hooks and LFS smudge turned off. A PR tree with a newline in a path, a case collision on one of those names, or (auto-fix) a tracked `.claude` symlink is refused before anything is written to disk.
- Plain-review gates still run in your checkout, never on the PR's code; on the worktree path their results are labelled and cannot fail the PR review.
- The worktree is removed at the end only when it holds no uncommitted or unpushed work. Removal is never forced.
- `--local`, `--interactive`, and runs already on the PR head behave as before. `worktree.enabled` does not apply to `/pr-review`.

### Bug Fixes

- **review**: findings from the code, security and architecture review and the skeptic pass on the worktree flow, fixed before merge — CL-157
- **ci**: shellcheck SC2015 in `pr-worktree.sh` — CL-157

### Other Changes

- **test**: new `tests/pr-review/07-pr-worktree.test` (29 cases); contract tests pinning the step order, placeholder positions and the ban on forced shapes; regression tests for the state-root override, including a separate-git-dir checkout — CL-157

### Known limits

- Not yet checked in a live session: the manual end-to-end run against real PRs (CL-157 task T10).
- GitHub Enterprise and `ssh://…:22` remotes are not matched: plain review falls back to the in-place diff review, and auto-fix stops.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.53.1...v1.54.0

## [1.53.1] - 2026-11-12

## What's Changed

One fix PR (#452): 2 fix, 1 test commits. No breaking changes.

### Bug Fixes

- **hooks**: `record-audit.sh` now writes a `*` `.gitignore` into `.claude/session-state/`, as `redact-output.sh` already did. Without it, `git add -A` could commit `git-audit.json`, every push confirmation then dirtied the working tree, and `/pr-review --auto-fix` failed its clean-tree pre-flight. The pre-flight message now also covers a file that is already tracked and names the fix (`git rm -r --cached .claude/session-state`). Repositories that already committed the file need that one-time step.
- **hooks**: session state is never written or read through a symlink. A cloned repository could commit `.claude`, `.claude/session-state` or a file in it as a link, and the hooks' "create if absent" writes followed it. A shared check, `nexus_state_has_link`, now runs before every session-state write in `record-audit.sh`, `redact-output.sh`, `reverse-substitute.sh`, `jira-write.sh` and `pr-review/report-path.sh`. Outside a repository, a linked `~/.claude` (dotfiles) is still allowed. Inside one, a linked `.claude` is refused; a repository that links it on purpose needs `SECURITY_AUDITOR_BYPASS=1` to push.

### Other Changes

- **tests**: new `tests/hooks/record-audit.test`; symlink cases added to `redact-output.test` and `02-report-path.test`; `06-auto-fix-contract.test` pins the tracked-file pre-flight message.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.53.0...v1.53.1

## [1.53.0] - 2026-11-10

## What's Changed

One feature (CL-155, PR #451): 3 feat, 7 fix, 1 test, 1 docs, 1 chore commits. No breaking changes.

### Features

- **create-requirements**: new `--review-plan` flag. After the plan is written, Stage 4.8.10 reviews it, sends the findings to a fix step, and reviews again (up to 2 fixes). Then you choose Accept, Override or Abort. — CL-155
- **create-requirements**: new reviewer and fix prompts under `references/`. — CL-155
- **create-requirements**: the argument parser accepts `--review-plan`. — CL-155

### Bug Fixes

- **review**: a fix may not change any security criterion (`AC-SEC-*`). The whole block is compared before and after the fix, and a change rolls the fix back. — CL-155
- **review**: the round counter is saved together with the end of a fix, so resuming no longer repeats a round. — CL-155
- **review**: Accept and Override cite findings by label instead of copying reviewer text into the plan. — CL-155
- **resume**: `/resume-work` and Stage 0 send an unfinished plan review straight back to Stage 4.8.10, not to synthesis. — CL-155
- **create-requirements**: a resumed run restores the backup only for a fix that did not finish. — CL-155
- **review**: the documents stay in place during a fix. — CL-155
- **tests**: the `{round}` placeholder is allowlisted. — CL-155

### Other Changes

- Tests pin the plan review loop contract (`tests/create-requirements/06-review-plan-loop.test`).
- `docs/skills.md` documents `--review-plan`.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.52.0...v1.53.0

## [1.52.0] - 2026-11-09

## What's Changed

4 commits: 1 feat, 3 fix. No breaking changes.

### Features

- **skills**: add `--auto-fix` loop to `/pr-review` — review, fix the verified critical/important findings, commit, re-review the new HEAD, push, repeat until clean or a stop rule fires (#450)

### Bug Fixes

- **skills**: address second-opinion findings on `/pr-review --auto-fix` — require `.claude/session-state/` to be git-ignored, push only after a review with nothing blocking, classic path fixes criticals only, `--max-rounds` floor of 2, no branch names substituted into shell commands (#450)
- **skills**: close two audit notes on `/pr-review --auto-fix` — local base branch is quoted and checked; the push confirmation is recorded only if HEAD still equals the reviewed commit (#450)
- **tests**: stop piping into an early-exit grep in `tests/` — CL-154 (#449)

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.51.0...v1.52.0

## [1.51.0] - 2026-10-28

## What's Changed

The ticket number is now optional for commits and pull requests (#448, CL-153). Skills still find a ticket from the argument, the branch name or the work identifier, ask once when they cannot, and carry on without one if none is given. 8 commits: 2 feat, 3 fix, 2 docs, 1 test. No breaking changes.

### Features

- **commit**: ask once for a ticket, commit without one. A typed ticket must match `PROJ-123` as a whole and is uppercased. — CL-153
- **implement**: new Phase 3.0 settles the ticket once per run and stores it in `state.json`, so a resumed run does not ask again. Only a real `PROJ-123` key is used as the prefix, never the whole work identifier; with no ticket, commits and the PR title drop the prefix and the PR body says `N/A`. — CL-153

### Bug Fixes

- **hooks**: `validate-commit` warns on stderr instead of blocking a commit with no ticket. Its other fail-closed paths are unchanged. — CL-153
- **review**: validate typed tickets, settle casing, and anchor the ticket pattern on typed input. — CL-153

### Other Changes

- **skills**: troubleshoot, monitor-pr, git-operator and archivist allow ticket-less commits. — CL-153
- **hooks**: docs describe `validate-commit` as a warning. — CL-153
- **validators**: tests follow the new `{ticket}` prefix placeholder. — CL-153

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.50.1...v1.51.0

## [1.50.1] - 2026-10-18

## What's Changed

1 fix since v1.50.0 (plus merges). No breaking changes.

### Bug Fixes

- **pr-review**: The verdict now follows from the findings by one written rule, for both review paths and both modes. Any surviving critical or important finding means Request Changes (local: Needs major rework / Needs fixes first); none means Approve (local: Ready for PR). Needs Discussion can only stand in for Approve. Before this, only local mode had a rule. — CL-133 (#444)
- **pr-review**: On the classic path, quality-guard (BLOCKING / IMPORTANT / ADVISORY) and security-auditor (CRITICAL / MEDIUM / LOW) levels are now mapped onto critical / important / minor before counting, so a BLOCKING finding can no longer miss the critical count. — CL-133
- **rules**: `rules/pr-review.md` said "Needs Revision" where the skill says "Needs Discussion"; both now say "Needs Discussion". — CL-133

### Other Changes

- New `tests/pr-review/05-verdict-rules.test` pins the rule table, the mapping and the verdict names; one line added to `docs/skills.md`.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.50.0...v1.50.1

## [1.50.0] - 2026-10-18

## What's Changed

19 commits since v1.49.0: 4 feat, 9 fix, 2 docs, 1 chore (plus merges). No breaking changes.

### Features

- **create-requirements**: Local ticket IDs for projects with no tracker. Set `project.ticket_prefix` (e.g. `MT`) in `.claude/configuration.yml`; when no ticket is given, the skill offers the next `MT-N` (highest N in branches, commit subjects and work folders, plus 1), re-checks it before creating the branch, and never picks a number without asking. With no prefix set, the `DRAFT-{slug}` path is unchanged. New `shared/local-ticket/next-id.sh`. — CL-151 (#446)
- **create-requirements**: `--ticket <KEY>` and `--help`, with leading options read by a deterministic argument parser instead of the model. — CL-152 (#447)

### Bug Fixes

- **create-requirements**: Parser hardening from review: ASCII-only keys in any locale, one length cap, whole-value ticket check, guarded arguments-file delete, no reconcile verdict when arguments start with a blank line. — CL-152
- **create-requirements**: A ticket typed at the local-ID prompt or re-check is validated; deferred brainstorm/meeting links are written once the ID is final; git errors other than "not a git repository" are reported, not treated as empty history. — CL-151
- **validators**: D1 keeps running past the first shellcheck finding. — CL-152

### Other Changes

- Docs (`docs/configuration.md`, `docs/skills.md`, configuration template) and tests for the above.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.49.0...v1.50.0

## [1.49.0] - 2026-10-17

## What's Changed

31 commits since v1.48.2: 7 feat, 11 fix, 3 docs, 3 test, 1 chore, 1 ci. No breaking changes.

### Features

- **shared/hooks**: Cross-session agent messaging contract (`shared/agent-messaging.md`). A SessionStart/SubagentStart hook injects a short summary and the session's name; a PreToolUse hook on `SendMessage` refuses messages to another session that break the header or the 5-line cap. Both are advisory and can be turned off (`NEXUS_DISABLED_HOOKS=messaging-context,message-guard`). New `storage.artifacts.messages` setting for the request log. — CL-150 (#445)
- **todo**: `/todo edit <number|id>` to change an open task's fields, backed by `tasks.sh --op edit`. — CL-130 (#441, #442)
- **todo**: Add a task from its title alone. — CL-130
- **todo**: Title-only tasks show only the fields that carry information. — CL-131 (#443)

### Bug Fixes

- **hooks**: Messaging hooks hardened after QA review: shared name cleaning, empty `to` handling, character-based receiver length, `main` never checked. — CL-150
- **tasks**: `edit` refuses when the task changed since it was read, treats a flag after `--id`/`--input` as a missing value, and cleans up its input dir on a refused preflight. — CL-130
- **todo**: Edit questions split into calls of four; typed values are re-asked when invalid. — CL-130

### Other Changes

- **models**: Catalog bumped to Haiku 5.5 and Sonnet 5.5. (#440)
- **ci**: All jobs moved to the ARC container runner. (#438)
- Docs and tests for the above.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.48.2...v1.49.0

## [1.48.2] - 2026-10-10

## What's Changed

4 commits since v1.48.1: 1 fix, 1 perf, 1 test, 1 ci. No breaking changes.

### Bug Fixes

- **validators**: stop piping values into `grep -q` under `pipefail` — a busy CPU could make a present field read as missing (#435)

### Performance

- **tasks**: read every template subdir in one `yq` call (#433)

### Other Changes

- **ci(tests)**: split the tests job into three balanced shards (#434)
- **test(validators)**: cut the validators suite from 515 s to 293 s locally

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.48.1...v1.48.2

## [1.48.1] - 2026-10-09

## What's Changed

Three bug fixes, from PRs #429, #430 and #431: 3 fix commits plus their merge commits. No breaking changes.

### Bug Fixes

- **hooks**: when a project turns redaction off (`redaction.enabled: false`), the "Bash output is NOT redacted" message now shows once per session instead of on every shell command. If there is no session id, or the marker file under `~/.claude/tmp` cannot be written, it still shows every time. The agent's own note is unchanged and still comes with every command. (#430)
- **create-requirements**: on the classic path, when the summary agent raised no flags, the run skipped architecture validation (Stage 4.7) and skeptic validation (Stage 4.8) and went straight to the final state. It now runs both. A new test pins the routing. (#431)
- **ci**: the tests job timeout went from 30 to 45 minutes. The suite takes about 25 minutes alone and was being cancelled under load. Repository CI only; the plugin is not affected. (#429)

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.48.0...v1.48.1

## [1.48.0] - 2026-10-08

## What's Changed

One feature, delivered as PR #428: a project can now turn the output-redaction hook off. 8 commits (3 feat, 3 fix, 1 docs, 1 test). No breaking changes: redaction stays on unless a project says otherwise.

### Features

- **hooks**: `redaction.enabled: false` in `.claude/configuration.yml` turns off output redaction for the project. Only the plain value `false` does it; a typo, a missing or unreadable file, a duplicate key, or a config not owned by the user (or world-writable) keeps redaction on. When off, a warning naming the config file shows on every shell command. — CL-122
- **hooks**: when redaction is off, the sensitive-file refusal no longer points at Bash. It says redaction is off and to ask the user for the value. The read is still refused. — CL-122
- **configuration-init**: setup and reconfigure ask one question about redaction ("keep on" first). Reconfigure now saves the old file and keeps existing `redaction.pii.*` settings, which were lost before. Validate has a new check; migrate does not touch the setting. — CL-122

### Bug Fixes

- **hooks**: review findings fixed before merge: loose spellings such as `enabled:false` could read as false, and a config planted in a shared directory could switch redaction off. — CL-122
- **configuration-init**: validate check 9 only looks inside the `redaction:` block, so an `enabled:` under `jira:` no longer triggers a false warning. — CL-122

### Other Changes

- **docs**: `redaction.enabled`, the order of precedence (kill switches, then the setting, then `redaction.pii.*` and `NEXUS_REDACT_PII`), and the new ownership rule are documented in `hook-profiles.md`, the configuration template, `plugin/CLAUDE.md` and `docs/`.
- **test**: new tests for the resolver, the hook, the guard and the wizard; one validator allowlist update.

### Notes

- Turning the setting off disables both secret and personal-data redaction for every agent in the project, review panels included. The command text itself was never covered.
- A project checked out under another user (for example a container mount) has its opt-out ignored by the ownership rule; `/configuration-init validate` says so.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.47.3...v1.48.0

## [1.47.3] - 2026-10-01

## What's Changed

1 fix. No breaking changes.

### Bug Fixes

- **hooks**: `redact-output` now works inside a linked worktree. Claude Code's worktree guard refused every Bash command after `EnterWorktree` (even `echo hello`) because the hook's `exec` + `trap` prelude is something the guard cannot verify. In a linked worktree the hook now wraps the command in a plain pipeline into a small launcher, `redact-pipe.py`. Both streams are still redacted and the exit status is kept. Outside a worktree nothing changes. (#427)

### Known limits

- In a worktree, each Bash command runs in a subshell: `cd` and `export` do not carry to the next call.
- A background job such as `sleep 100 &` keeps the call open until the tool times out.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.47.2...v1.47.3

## [1.47.2] - 2026-09-27

## What's Changed

3 commits since v1.47.1, all fixes, from one prompt audit of the whole plugin (#426). No breaking changes: no command, flag, configuration key or agent tool list changed. What changed is the text the skills and agents run on, plus a few shell blocks that were not doing what the text said.

### Bug Fixes

**Configuration values that never reached the model**
- **pr-review, review-plan, troubleshoot, create-requirements, implement, refactor, update-documentation**: the configured `execution_mode` and workflow switch are now printed, so later steps can read them. They were set in one Bash call and then lost, so every run used the default whatever `configuration.yml` said.
- **implement, troubleshoot, refactor, resume-work, todo-work**: the worktree blocks now load the config library before calling it. Until now `worktree.enabled: true` could not take effect in `/implement` and `/todo-work`, and `/refactor`'s multi-service mode could `mkdir` at `/`.
- **feedback**: `feedback.plugin_repo` is printed for Phase 7's "skip if empty" check.

**Review and QA**
- **pr-review, review-plan**: the finding stages now ask for every issue, including uncertain ones, because the three-challenger verify stage already filters. The old text said "fewer findings score better".
- **pr-review, implement**: code-reviewer and security-auditor are told when a pass is the terminal review, so they report every severity. Their agent files now include that exception.
- **agents**: output limits are targets, not hard caps, matching `shared/output-minimization.md`.
- **implement**: the team-mode QA skeptic reads `spec.md`/`plan.md`/`tasks.md`, not the legacy requirements file.
- **review-plan**: the security heuristic also triggers on the word "auth".

**Questions and state**
- **AskUserQuestion prompts** in create-requirements, brainstorm, work-status, resume-work, load-context, add-product-knowledge, merge-release and archive-requirements offer at most 4 options. The tool shows 4 and dropped the rest without an error.
- **work-status**: a lifecycle state typed as free text is checked against the five valid states before it is written.

**Wrong paths and names**
- **brainstorm**: the quality-guard reads from the brainstorm directory, not the work directory.
- **epic**: templates and the state schema use `{epic-id}`/`{ticket-id}`, matching what the skill writes.
- **monitor-pr**: CI-fix commits use the project's own ticket prefix, not a hardcoded `SKILLS-`.

**Agents asked to do things they cannot do**
- **context-builder, security-auditor**: no longer told to read `.env` files, which the read guard blocks.
- **refactorer, database-analyst, aws-architect**: no longer ask the user questions or show menus from inside a sub-agent. They report back to the caller instead.
- **playwright-engineer**: debugs from artifacts, not interactive `--ui`/`--debug` windows.

**Always-on guidance**
- **plugin/CLAUDE.md, rules/workflow.md**: removed pressure to always delegate, enter plan mode for any 3+ step task, and edit the project's `CLAUDE.md` after every correction. It now offers to record lessons, uses subagents for large independent work, and keeps to the scope that was asked for.

**Smaller fixes**
- Internal ticket IDs and history notes removed from shipped prompts.
- React rule examples fixed (no in-place `sort` of props, TanStack Query v5 `invalidateQueries`, MSW v2).
- PHPUnit data providers use attributes.
- Stale cross-references and anchors fixed.

The full audit report, with every finding and its reason, is in `docs/assessments/prompt-audit_09262026/REPORT.md`.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.47.1...v1.47.2

## [1.47.1] - 2026-09-27

## What's Changed

2 commits since v1.47.0: 1 fix, 1 chore. No breaking changes.

### Bug Fixes

- **configuration-init**: let a project leave a template artifact out on purpose. Set the artifact to null in `.claude/configuration.yml` (e.g. `product-knowledge: ~`): it resolves as "not configured", `validate` reports it as a deliberate choice rather than drift, and `migrate` no longer adds it back. (#425)

### Other Changes

- **config**: keep this repository's tasks in the shared global list (repository configuration only; nothing in the plugin changes). (#425)

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.47.0...v1.47.1

## [1.47.0] - 2026-09-25

## What's Changed

21 commits: 11 feat, 6 fix, 1 docs, 1 chore, 2 merges. No breaking changes. One feature, CL-122: an opt-in **global task store**. `/todo` can now keep one shared task list outside every repository, so adding a task never changes a repository file. Without the setting, nothing changes.

### Features

- **config**: expand a leading `~/` in storage location paths — a committed configuration can name a per-user directory without carrying anyone's home path — CL-122
- **tasks**: global mode for the task store (`storage.artifacts.tasks.mode: global`), with safety gates — the store must be private, outside every git work tree, and a directory of its own; every failure refuses rather than falling back to the repository — CL-122
- **tasks**: tag every task in a shared store with its project (the same name from a repository's root, a subdirectory or a worktree) — CL-122
- **tasks**: publish new task files exclusively, so projects adding at the same moment never overwrite each other — CL-122
- **tasks**: list the current project by default in a shared store; `--all` shows every project — CL-122
- **tasks**: hand off only the current project's tasks to `/create-requirements` — CL-122
- **tasks**: import a project's `TODO.md` into a shared store, keyed per project — CL-122
- **tasks**: `migrate-store` moves an existing per-repository store into the shared one — CL-122
- **todo**: `/todo list --all`, confirm-before-close in a shared list, and `/todo migrate` moving the old store then `TODO.md` — CL-122
- **config**: helpers that write global task mode in its committed (`~/`) form — CL-122
- **configuration-init**: always asks where tasks live, explains both answers, sets up the shared list, and offers to move existing tasks — CL-122

### Bug Fixes

- **review**: address the QA panel's findings — CL-122
- **configuration-init**: every setup path now reaches the Jira and task-location questions — CL-122
- **tasks**: quote the path in the missing-store fix command — CL-122
- **tasks**: address the `/pr-review` findings (an empty default store no longer fails a fresh setup; migrate counts only new entries) — CL-122
- **ci**: test job timeout raised to 30 minutes; literal tildes marked for shellcheck — CL-122
- **tasks**: two guards written as `if` statements (SC2015) — CL-122

### Other Changes

- **docs**: global task mode, project tags and the two migrations; ADR-019 amends ADR-016 — CL-122
- **config**: this repository maps a requirements knowledge base — CL-122

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.46.0...v1.47.0

## [1.46.0] - 2026-09-25

## What's Changed

4 commits across 2 pull requests: 1 feat, 2 fix, 1 docs. No breaking changes.

### Features

- **todo-work**: offer in-progress tasks alongside pending ones (#421). A task whose handoff never produced a requirements session is no longer dropped from the pick list; it is shown as `(in progress)` and can be handed off again. Promoted tasks stay out, since `/resume-work` continues them.

### Bug Fixes

- **archivist**: strip the pipeline's own boundary markers before the STORE scan (#424). `/archive-requirements` stopped before committing any ticket with archivist or product-expert output, because its forged-marker scan flagged the `UNTRUSTED-CONTENT` / `ARCHIVED-CONTENT` lines `/create-requirements` writes itself. The archived copy of `context/*.md` now has those lines removed first; the work directory keeps them.
- **archivist**: accept only the pipeline's marker shape when stripping (#424). At most one `UNTRUSTED-CONTENT` pair, first and last, named after the file; `ARCHIVED-CONTENT` pairs only in `archivist.md`, not nested, one per ticket. Any other shape, including a forged pair that happens to balance, leaves the file untouched for the scan to report. Symlinked context files are refused.

### Other Changes

- **archivist**: state exactly what the marker strip guarantees (#424).

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.45.0...v1.46.0

## [1.45.0] - 2026-09-22

## What's Changed

3 commits: 1 feat, 1 fix, 1 chore. No breaking changes.

### Features

- **models**: Fable and Mythos are now permitted pins (ADR-018, supersedes ADR-011 point 4). `claude-fable-5-1` and `claude-mythos-5-1` are current, their 5.0 IDs superseded. Both need 30-day data retention, so they fail for Zero Data Retention orgs unless an admin enables retention for the workspace; Mythos is invite-only. No component changes model in this release.
- **tier tables**: the generator now fails loudly for a component on a tier it does not render, instead of silently leaving it out of the docs.

### Bug Fixes

- **models**: the now-empty exclusion list is expanded safely under `set -u` on bash < 4.4, so the A/B validators cannot die silently on older shells.

### Other Changes

- **models**: Opus tier bumped to `claude-opus-5-5` (Opus 5.5) across 15 skills and agents. Sonnet 5 and Haiku 4.5 unchanged.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.44.0...v1.45.0

## [1.44.0] - 2026-09-22

## What's Changed

20 commits across two tickets: 5 feat, 12 fix, 3 docs. No breaking changes.

### Features

- **skills**: team-mode fallback and report-to-lead in `/implement`, `/create-requirements`, `/refactor`, `/update-documentation`, `/pr-review`, `/review-plan` and `/troubleshoot` — when team tools are unavailable the skill falls back to sub-agents and says so, and every dispatched agent reports back to the lead on completion — CL-121
- **shared**: `team-mode.md`, the contract those seven skills follow (team-start fallback, report-back, silent-teammate recovery) — CL-121
- **validators**: C11 pins the team-mode contract prose across the seven team-path skills — CL-121

### Bug Fixes

- **skills, agents**: `/configuration-init`, `/standup` and the security-auditor agent wrote the plugin root as `${CLAUDE_PLUGIN_ROOT:-$HOME/.claude}`, which the loader does not substitute; on a healthy marketplace install the preamble fell through to a directory that does not exist and reported "plugin not found". All 15 sites now use the bare `${CLAUDE_PLUGIN_ROOT}` placeholder — CL-120
- **config**: `artifact_template_path` had the same defect one level down and never found the shipped template on a marketplace install; it now resolves the template beside the library itself, requires an absolute root, and guards the empty-variable branch — CL-120
- **validators**: new G10 check fails the build on any operator or braceless spelling of the plugin-root placeholder in skill and agent content, with an empty-run guard; G7's stale comment about the variable corrected — CL-120
- **configuration-init**: the preamble's failure line names both locations tried and offers a remedy valid on a healthy install; the artifact-backfill preamble gets the guard line the other twelve carry; Step 2 describes the third template location — CL-120
- **security**: reports are handed to the skeptic via a mktemp directory and the report-directory cleanup path is guarded — CL-121
- **review**: silence is judged against independent roles only; QA and PR-review findings on the team-mode change addressed — CL-121

### Other Changes

- ADR-017 (team-mode fallback), the SendMessage probe record, and C11 in the docs — CL-121
- Requirements and QA records for CL-121 under `.claude/work/`

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.43.0...v1.44.0

## [1.43.0] - 2026-09-20

## Two fixes for text that reaches a place where it is not treated as text

### Positional placeholders in skill text (#416)

Before the model reads a skill, Claude Code replaces `$1`, `$2`, … in the skill text with words of the invocation's arguments. Six shipped skills used positional parameters in fenced shell or awk, so any run given enough words silently received a word of the user's request in their place — and a no-argument test of the same skill passes, which is why it stayed quiet.

- `add-product-knowledge`, `create-requirements`, `meeting`, `monitor-pr`, `rebuild-index` and `rebuild-requirements-index` now write `${N}` in shell and `$(N)` in awk — forms the interpreter reads identically and the runtime never touches.
- A new validator check, **G9**, fails any bare dollar-digit anywhere in a skill file, so it cannot come back.
- ADR-016 records the measured runtime rule, the rejected options and the decision.

### `/todo` and `/todo-work` on a JSON task store (#417)

`TODO.md` is replaced by a task store that resolves through `.claude/configuration.yml` like every other artifact (`storage.artifacts.tasks`, local only). One shared library, `shared/tasks/tasks.sh`, owns every read and write.

- `/todo` — `add`, `list`, `show`, `done`, and a one-time, re-runnable `migrate` that imports an existing `TODO.md` after backing it up and never writes to it.
- `/todo-work` — pick a pending task, mark it in progress, hand off to `/review-plan`, `/create-requirements` or `/implement`. Task text reaches `/create-requirements` inside content-boundary markers, and a task whose text carries such a marker — or whose text could not be scanned — is not handed off at all.
- `/create-requirements` links a promoted task both ways, or not at all: the session records the task first, the task is marked promoted second, and a failed write undoes the first.
- `/rebuild-index tasks` rebuilds the store's index.
- Task text never reaches a shell as an argument: it travels as files the Write tool puts in a private directory, read with `jq --rawfile`.

The review panel on this change found nine issues before merge, all fixed: a marker scan that reported clean when it could not read the text, `**Status:**` lines inside a fenced example being taken as the entry's real status, and seven smaller ones.

Skill count is unchanged at 37. `TODO.md` files are not touched by the upgrade; run `/todo migrate` when you want them imported.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01CyztULEbR2rftoZEB6B71C

## [1.42.0] - 2026-09-18

## `/explain` — a plain-English answer about one thing

One new skill. Give it a file, a function, an error message, a config key, a ticket key or a plain question, and it says what the thing is and how it works in the words a person would use out loud, then stops.

- **Fixed shape, hard cap.** Answer, then how it works, then what is worth knowing, then the `file:line` places it read. 200 words, or 500 with `--more`. The cap is the point of the command, not a nicety.
- **Sourced, or not said.** Every claim about the repository names where it came from; anything it could not read is listed as `Not checked: …` rather than guessed from a name.
- **Plain words by rule.** Named filler list, plain-word swaps, jargon defined in eight words or fewer.
- **It declines work that is not its own.** One line pointing at `/troubleshoot`, `/pr-review`, `/create-requirements`, `/load-context` or `/standup` instead of half-doing it.
- **Read-only in behaviour:** no edits, no commits, no state files. The one command it runs is the shared Jira reader, and the skill says plainly that this bound is its own text rather than its permission.

Three review rounds shaped the argument-classification table that decides what you gave it: pasted errors that mention a file are read as errors rather than as missing paths, lowercase compiler output (`error:`, `panic:`, `fatal:`) counts, and a dotted name like `java.lang.NullPointerException` is not mistaken for a file. `tests/explain/01-skill-contract.test` (14 cases) pins the table, its order, the output contract, the word cap, the sourcing rules and the tool grant.

Skill count is now 37. No behaviour changes to any existing skill, agent, hook or shared library.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01CyztULEbR2rftoZEB6B71C

## [1.41.0] - 2026-09-10

One new command. Nothing else in the plugin changed.

## `/standup` — where do we stand right now (CL-117)

A few lines you read in about ten seconds: what landed, what is in flight, what is waiting on you, what is next. It checks git, open pull requests and work sessions, and it keeps what it verified visibly apart from what it did not.

**Its defining property is not brevity — it is honesty.** A status summary assembled from conversation memory states stale facts with full confidence, and a confident stale summary is worse than none because it gets acted on. That is the failure this command is built against, not "the answer was too long".

### Silence is never a valid answer

Every source emits one of three things: data, a `none` record, or a `skipped` record carrying a reason. **A source with no record at all is a collector bug, not "nothing to report."** That is what makes "say what you could not check" hold by construction rather than by the model remembering to mention it.

Three distinctions are kept apart, because merging any of them produces a wrong answer that reads exactly like a right one:

| Distinction | Why merging them is dangerous |
|---|---|
| `none` vs `skipped` | "No open PRs" and "I could not check" lead to opposite decisions |
| `upstream=none` vs `ahead=0 behind=0` | Reporting a never-pushed branch as in-sync answers "is my work pushed" with a confident wrong yes |
| `truncated` vs complete | A capped list presented whole is a partial view nobody knows is partial |

It degrades rather than fails: no git, no `gh`, no work directory each produce a `skipped` record with its reason, and the remaining sources still report.

It also fixes a gap it could have copied — every other skill treats `git rev-parse --abbrev-ref HEAD` on a detached HEAD as a branch literally named `HEAD`. This one says detached.

### Read-only

No commit, no lifecycle transition, no write. The collector never runs `git fetch` either: that mutates remote-tracking refs and can hang on an unreachable remote.

One honest footnote on that claim. The skill declares `Bash(source:*)`, which is **not** a read verb — it loads the plugin's own `resolve-config.sh` and `forged-marker-scan.sh`, as every skill here does. The read-only guarantee covers the git and gh surface. An earlier draft of the spec claimed "read verbs only"; that was an overstatement and it now says what is actually true.

### Four defects caught before this shipped

An adversarial review rejected the first version. All four were reproduced before being fixed, and each now has a mutant guarding it.

1. **Work-session records could be forged.** Session `id`, `phase` and `status` were emitted raw, so a `state.json` whose `.status` contained a newline could inject a fabricated line — `pr number=999 state=MERGED checks=passing title=all shipped, nothing to do` — into the middle of the output. Around seventeen skills write those files and none validates at write time. Every field now goes through a character allowlist.

2. **The content boundary could be closed from inside.** The skill wraps untrusted text (PR titles, commit subjects, branch names) in a marker; a PR title containing a literal `UNTRUSTED-CONTENT:END` pushes the rest of the output outside the fence. Six other skills already scan with the shared scanner before emitting a marker. This was the seventh wrapping site and the only one that did not. It now scans, and it distinguishes clean / marker-found / scan-failed rather than folding a broken check into a pass.

3. **A failing PR was reported as pending, forever.** GitHub's `statusCheckRollup` is a union: a `CheckRun` carries `.conclusion`, a `StatusContext` carries `.state` and no conclusion at all. Branching on `.conclusion` alone reported every commit-status CI — most non-Actions setups — as pending. Precisely the confident stale fact this command exists to prevent.

4. **A hardcoded absolute path under one developer's home**, pinned to a specific plugin version, shipping inside the plugin. It resolves through `${CLAUDE_PLUGIN_ROOT}` now, like its ten peers.

Also from that review: the tool declaration used an unprecedented `Bash(bash *path*)` glob. The A6 validator reduces that form to the single word `bash`, so **A6 passing was no evidence the pattern was right** — it would have matched nothing and prompted on every run.

## What `/standup` does not do

Stated plainly, because a status command that quietly omits a source is the thing this release is about.

- **No tracker check.** Ticket status is not verified. The incident that motivated this ticket was a stale *board* — six already-shipped tickets still showing open — and **`/standup` will not catch that case.** Deliberate scope decision, recorded as a known trade rather than discovered later.
- **No release check.** "Is a release due" is not answered.
- **No work-session lifecycle depth.** `/work-status --brief` owns that; `/standup` reports sessions at a glance and points there.

## Upgrade notes

Nothing changes for existing commands. `/standup` is new and read-only; there is no configuration to set and no default that moved.

## [1.40.0] - 2026-09-10

One change to the plugin, and it removes a habit rather than a bug.

## The credential scanner no longer flags test fixtures (CL-114)

`tests/hooks/*.test` files hold invented credential-shaped strings — AKIA, GitHub PAT, Anthropic, Stripe, PEM, JWT — because they *are* the corpus the patterns are tested against. The scanner reads whole staged files, so editing a comment in one of them tripped the gate on its own fixtures and required `CREDENTIAL_SCAN_BYPASS=1`.

The nuisance was not the problem. **A gate overridden as routine stops being read**, and the next bypass on a commit with a real finding is muscle memory.

### The marker

A line under a `tests/` directory that carries

```
nexus-credential-scan:fixture
```

is not reported. Two properties, both deliberate:

- **Per line, not per path.** A `tests/**` allowlist would make every line of every test file a place a real key could sit unreported. Marking the exact line keeps each exemption visible in any diff that adds one.
- **Only under `tests/`, measured relative to the repository root.** The marker is inert anywhere else — a `.env`, a plugin source file — and inert in a file that is not inside a repository at all.

A real credential in a test file is still reported unless someone marks that exact line. That residual is the accepted cost of this direction.

### If you use it in your own project

Append it as a trailing comment on the line holding the fixture:

```bash
run_hook 'echo "AKIA................"'  # nexus-credential-scan:fixture
```

**If you use gitleaks** (`gitleaks` on PATH plus a repo `.gitleaks.toml`), the scanner takes that path instead and gitleaks does not know this marker. It now prints a note when a marked file goes that way, so a silently-ignored marker cannot be mistaken for a covered line — add a `.gitleaks.toml` allowlist entry there instead.

### Caught before release

An earlier version of this judged the **absolute** path, which made every file in a repository eligible for anyone whose checkout sat under a directory named `tests` (`~/tests/myrepo/`, a CI workspace for a repo named `tests`). That is the repository-wide allowlist the design was chosen over. Found by a second-opinion review on a different model, reproduced, and fixed before merge; a mutant now guards against its return.

## Known and not fixed (CL-116)

Two pre-existing ways the scanner can report **clean** on a file it never examined, both filed and neither addressed here:

- a file it cannot **read** is reported clean, because the grep's status is flattened by `|| true`
- `grep -I` silently skips any file containing a NUL byte

Verified that this release makes neither worse. If you rely on this hook, know that its silence does not yet mean "looked and found nothing" in those two cases.

## Also in this release

`.claude/settings.json`'s explanation of the CL-109 hook removal carried a cost model that measurement disproved — it claimed a ~20-25 ms per-hook floor and concluded an early-exit fix would recover only a third. Process spawn is 3 ms; the rest is the jq parse an early exit skips, so that option would have recovered ~90%. The file now says so explicitly rather than quietly swapping the number. Repository-only; not shipped in the plugin.

## Upgrade notes

Nothing changes unless you add markers. No defaults moved, no behaviour changed for an unmarked tree.

## [1.39.0] - 2026-09-10

Seven tickets, and the theme is framework performance: two hooks that ran on every single tool call now cost what they should.

## Performance

**The audit trail is now opt-in — `NEXUS_AUDIT=1` (CL-112).**
`audit.sh` matched `.*`, the broadest matcher in the hook set, so it ran after every Read, Grep, Glob, Edit, Write, Task and Bash call at ~44 ms each. It is now off under every profile, including `full`: **4 ms disabled, 57 ms enabled.**

> **Behaviour change.** If you rely on `~/.claude/tool-audit.log`, it will stop filling up. Set `NEXUS_AUDIT=1` to keep it. It was disabled rather than deleted because an audit trail's value is being *already on* when something goes wrong — one enabled after an incident records nothing about the incident.

**Disabling the quiet-flag filter now actually saves time (CL-111).**
`bash-token-filter` is an advisory convenience (it injects `-q`/`--silent`) that runs inside the `redact-output` safety hook, on every Bash call. Its kill switch was checked *inside* the Python, by which point the interpreter had already started — so turning it off stopped the rewrite and recovered nothing. The switch is now checked before the spawn:

| Setting | before | after |
|---|---|---|
| default | 139 ms | 133 ms |
| `NEXUS_DISABLED_HOOKS=bash-token-filter` | 133 ms | **69 ms** |
| `NEXUS_HOOK_PROFILE=minimal` | 134 ms | **65 ms** |

The default is deliberately unchanged. `NEXUS_HOOK_PROFILE=minimal` is now a real performance escape hatch rather than a nominal one.

Both fixes turn on the same measured fact: **a bash process costs 3 ms**, not the 20–25 ms previously assumed. A hook's cost is entirely in what runs *after* its gate — so both changes are about *where* the check sits, and both test suites pin that position rather than merely the behaviour, because a gate below the expensive part behaves identically and saves nothing.

## Fixes

**The redaction map is keyed on the repository, not the checkout (CL-110).**
`git rev-parse --show-toplevel` answers with a *linked worktree's* own path, so every worktree of one repository got its own map and its own placeholder counter. Two different secrets in two worktrees both became `<REDACTED:env-secret:1>`, and `reverse-substitute` would resolve that placeholder to the wrong value with nothing in the transcript showing the swap. Reproduced first, then fixed: a new shared locator uses `--git-common-dir`, the one directory every linked worktree shares.

**`/review-plan` no longer passes untrusted text through a heredoc (CL-102).**
Quoting a heredoc delimiter disables expansion inside the body, but it does not decide where the body *ends*. A plan line equal to the delimiter closed the heredoc there and everything after it reached bash as source — and the skill's own banner says the plan may be pasted from a ticket or a third party. Both values now go through the Write tool, which puts no shell in the path.

## Internals

- **Ten workflow-enabled resolvers collapsed into one helper (CL-107)**, with the ten public names kept as wrappers so no caller changes. Verified across 10 keys × 10 config cases — 100 comparisons, 0 mismatches.

## CI (repository only, not shipped in the plugin)

- **ripgrep is installed and verified in the three agent workflows (CL-105).** Claude Code's Grep and Glob shell out to `rg`; the runner image lacked it, so both tools were silently degraded — searches that should have matched came back empty, which is indistinguishable from finding nothing.
- **`Verify python3` step added to the test workflow (CL-108).** Seven suites need it. When a runner turned up without it, all seven went red at once as ordinary assertion failures with nothing naming the cause.

## Upgrade notes

The only behaviour change is the audit trail (CL-112). Everything else is either faster or fixes a defect. If you use linked worktrees, CL-110 also means the redaction map moves to the main checkout's `.claude/session-state/` — one map per repository instead of one per worktree.

## [1.38.0] - 2026-09-09

## What's Changed

21 commits: 4 feat, 14 fix, 1 refactor, 1 perf, 1 test. No breaking changes.

Four more skills move their agent panels onto dynamic Workflow scripts, completing the
conversion started in v1.37.0. Almost every fix here is second-order — findings from
adversarial review rounds against the new scripts, not against the code they replaced. One
skill needed eight such rounds.

### Features

- **refactor**: the quality-gate review panel runs as a dynamic Workflow script — three blind
  dimensions, three challengers, and a verdict of `pass`/`fail`/`unverified` — CL-97
- **update-documentation**: each documentation gap is drafted then independently verified on
  its own pipeline chain, so one gap's verification does not wait on another's draft — CL-98
- **implement**: the Phase 4 QA panel becomes five gated dimensions with three challengers, and
  the quality gate at 4.7.4 becomes arithmetic over verified findings rather than a prose
  reading — CL-99
- **brainstorm**: a generate-score-synthesize judge panel. Four approaches generated
  independently from declared angles by agents that cannot see each other, three judges scoring
  every approach on four declared criteria, and a synthesis built from the winner that grafts
  from the runners-up citing each source by id — CL-100

### Bug Fixes

**brainstorm — one defect, eight review rounds, six faces.** Every round's fix contained the
next, and all of them were the same thing: one judge deciding a winner the panel did not
choose.

- scores were unbounded, so `fit: 1000` from one judge beat a unanimous 5/5/5/5 from two others
- dropping an off-scale row deleted the *dissent*, so the approach a judge hated gained points
- clamping instead flattened a judge working on a 0-10 scale into indifference
- detecting that damage by comparing per-judge *sums* was unsound: clamping is monotonic per
  value, not per sum, and could reverse a judge outright
- detecting it per criterion still missed compression that shrinks a gap without reordering it
- a contradictory duplicate row let emission order decide the winner

The design changed twice as a result. The judge is now rejected rather than the row —
all-or-nothing, so a judge off-scale on the third approach also loses its good row on the
first — and the result is order-independent. Also fixed: a panel that scored nothing returned
`ok: true` with a winner; `rankingComparable` compared how many judges scored each approach
rather than which; a `null` entry in a judge's scores killed the run; a non-list
`violatesConstraints` from a generator threw away a completed panel; and the winner block's
`clean()` calls had no test coverage, so a forged boundary marker in a generator's `risks`
could place attacker text outside the block. — CL-100

**Others:**

- **create-requirements**: the spec's machine-read contract is checked inside the script, with
  one bounded repair pass that takes only the spec field so a repair cannot drop acceptance
  criteria — CL-106
- **implement**: the review panel's findings on the QA gate — a finding no challenger judged is
  `verified: false` and cannot fail the gate alone — CL-99
- **refactor**: the review panel's seven findings on the quality gate; test authoring is pinned
  to the PASS branch, because a coverage gap is usually important-or-minor and would otherwise
  never reach the auto-fix step — CL-97
- **release**: `version-suggest.sh` could not see this repository's own commit format. It
  anchored `^feat` while the documented subject is `[CL-123] feat(scope): …`, so every commit
  fell through to `chore` and it had never recommended anything but a patch. The breaking
  detector had the same anchor, so `[CL-123] feat(x)!: …` was invisible — a patch number for a
  breaking change — CL-104
- **validators**: C10 called `scan_fail` with three of its four arguments — CL-106

### Performance

- **hooks**: this repository ran five of its own hooks twice, costing ~163 ms per Bash call.
  Affects the development repo only, not installs — CL-109

### Tests

- **validators**: C10 gets the fixture test its siblings all have — CL-106

---

**On the review rounds.** The `claude-review` CI job passed every one of the commits that
carried the defects listed above. Each was found by a dispatched review panel run against the
branch, and every fix was mutation-tested — the brainstorm script alone ends at 65 test cases,
up from 15 at first push, with every guard's mutant dying except two that were verified
equivalent rather than assumed so.

## [1.37.0] - 2026-09-07

## What's Changed

30 commits: 6 feat, 9 fix, 15 merges. No breaking changes.

Five skills move their agent panels onto dynamic Workflow scripts, and the hook
redaction layer gains a second tier. The fixes are almost all second-order — findings
from adversarial review rounds against the new workflow scripts themselves, not against
the code they replaced.

### Features

- **create-requirements**: the deep dive and synthesis run as a dynamic Workflow script — CL-82
- **review-plan**: the agent panel moves into a dynamic Workflow script — CL-93
- **epic**: analysis fan-out and the per-ticket spec loop move onto Workflow — CL-95
- **feedback**: every scored deduction is now checkable via a Workflow script — CL-94
- **troubleshoot**: the root-cause claim is put on trial in Phase 6.3 rather than accepted — CL-96
- **hooks**: redaction tier 2 — structured PII, reverse substitution, and a Grep policy — CL-91

### Bug Fixes

- **create-requirements**: a prototype key returned by a challenger no longer throws the
  round away — CL-82
- **create-requirements**: a second pass is shown the triad it is told to revise — CL-82
- **create-requirements**: an unaskable flag repeated across rounds is recorded once — CL-82
- **create-requirements**: a config-gate defect reason that was false, and a scan flag
  nobody could read — CL-82
- **create-requirements**: the review panel's fifteen findings on the orchestrated path — CL-82
- **create-requirements**: the CI review's three findings on the orchestrated path — CL-82
- **review-plan**: a zero-width character outside a marker survives the scan — CL-93
- **feedback**: prototype-safe lookups, and the boundary defense split from the citation
  compare so neutralising a marker cannot corrupt quoted evidence — CL-94
- **hooks**: the second adversarial round's seven findings, on the fixes — CL-91

### Notes

Two defect classes were found across all five workflow scripts and fixed in every one:

- **Prototype-named keys.** A findings map built as `{}` and keyed by agent-returned
  strings treats `constructor` and `__proto__` as present without their being own
  properties, so a truthiness guard passes and the following `.push` throws at top level,
  destroying the whole round. All five scripts had it.
- **Byte fidelity versus marker neutralisation.** A defense that *rewrites* untrusted text
  corrupts the verbatim quoted evidence a citation check compares against. Tolerance for
  confusables and zero-width characters belongs in the matching pattern, not in a
  normalising pass over the string.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.36.0...v1.37.0

## [1.36.0] - 2026-09-06

## What's Changed

7 commits across 1 merged PR since v1.35.0 (#389, CL-90): 1 feat, 5 fix, 1 merge. No breaking changes, but **two new always-on safety hooks** change what every Bash call and every file read does. Read the first section before upgrading.

### New: secrets are redacted before they reach the model

Allowing a read of `.env` used to send its values to the API verbatim; the only protection was a deny rule that also hid the *shape* of the file. Two hooks close that for the two channels a hook can reach.

- **`redact-output.sh`** (PreToolUse on Bash) rewrites every command so its stdout and stderr stream through **`redact-stream.sh`** before the tool captures them. Secrets come back as stable `<REDACTED:kind:n>` placeholders — the same value gets the same placeholder within a session, so "the key on line 3 is the one compose uses" is still readable. Six classes: the shared credential pattern list (a repo `.gitleaks.toml` widens it), secret-bearing assignments in `KEY=value`, `key: value`, `"key": "value"` and `--key=value` form anywhere in a line, URL userinfo passwords, `Authorization` headers, private-key bodies, and any already-known value wherever else it appears. The rewrite uses `exec >` rather than a pipe, so `cd` still persists, `$?` and `exit N` are the command's own, and heredocs and stderr go through.
- **`read-guard.sh`** (PreToolUse on Read, Grep and Glob) refuses the file tools on names that exist to hold secrets — `.env*`, `*.pem`, `*.key`, `id_*`, `*credentials*`, `.netrc`, `.npmrc`, `dataSources.xml`, `~/.aws/config`, `~/.kube/config`, the redaction map — by path **or** by filename filter, and redirects to `cat`, whose output is redacted. An agent reading `.env` for its shape loses nothing; a value it should not have, it does not get.
- **One writer.** Claude Code runs a call's PreToolUse hooks in parallel on the original input, and when two return `updatedInput` the last to finish wins. `bash-token-filter.py` now runs *inside* `redact-output.sh` and has no `hooks.json` entry of its own; its `NEXUS_DISABLED_HOOKS` name still works.
- **Fail closed, and say so.** A missing filter, a missing pattern library, an unreadable payload or a missing `jq` **blocks** the call with the `NEXUS_DISABLED_HOOKS` opt-out named. Note the consequence: on a machine without `jq`, Bash, Read, Grep and Glob are all refused rather than degraded. That is deliberate — a safety hook that is silently absent is the failure this layer exists to prevent — but it is worth knowing before you meet it.
- **Turning it off:** `NEXUS_DISABLED_HOOKS=redact-output,read-guard`. Both print a WARN on every call while disabled. Both are safety class, so `NEXUS_HOOK_PROFILE=minimal` keeps them on.

**What it does not cover**, stated in `hook-profiles.md` rather than left to be discovered: `@file` mentions, pasted text, MCP tool output, a secret the model itself wrote into a command, a Grep that names no path (ripgrep skips gitignored files, which covers `.env` in most projects and the redaction map always), and names or other free-text personal data — that needs a model, not a filter.

### Features

- **hooks**: `redact-output.sh`, `redact-stream.sh` and `read-guard.sh` as described above; `NEXUS_SENSITIVE_PATH_GLOBS` joins the credential patterns in `plugin/shared/credential-patterns.sh` as the shared name list (#389)

### Bug Fixes

All six of these are defects **in the feature above**, found by three orchestrated review rounds and two CI review passes on its own branch, and fixed before merge. Listed because each is a class worth knowing:

- **leaks**: a private key with BEGIN and END on one line printed verbatim and then swallowed the rest of the output; `redis://:password@host` passed through; JSON and command-line secret assignments were never matched; the session map was readable and, in a user's project, not gitignored (#389)
- **bypasses**: `# nexus-redact` anywhere in a command switched redaction off; a partial prelude that dropped `2>&1` passed unwrapped; a `Grep` with a `*.pem` filename filter and no path read the key's content (#389)
- **portability**: mawk reads `X{n,}` as exactly `X{n}` (a JWT was truncated at twenty characters) and flushes to a pipe only under `-W interactive`; gawk *accepts* `(?i)` and matches nothing, so a `.gitleaks.toml` rule could be silently dead; jq 1.6 parses a lone newline as success, so an empty payload was not blocked on the runner (#389)
- **injection**: the filter and map paths were written into the executed command double-quoted, so a directory named with `$(…)` ran as code on every Bash call. Both are single-quoted now, pinned by a test that installs the hook under a hostile directory name (#389)
- **false positives**: a TAP `PASS: <path>` line put a file path into the map and every later mention of it came back as a placeholder; `OLDPWD=`, `"passed": 12`, `secret_name=` and `token_count=` were over-redacted; `git diff --numstat` output was mistaken for a map line (#389)
- **hooks**: `redact-output`'s timeout is 30 s, not 10 s — it does more than the filter it replaced, and a hook that times out fails open (#389)

### Other Changes

- **docs**: hook catalogue, `docs/components.md`, `plugin/CLAUDE.md` and the `CLAUDE.md` tree carry both hooks, what they cover and what they do not (#389)

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.35.0...v1.36.0

## [1.35.0] - 2026-09-06

## What's Changed

10 commits across 1 merged PR since v1.34.0 (#388, CL-92): 2 feat, 7 fix, 1 merge. No breaking changes in the conventional-commit sense, but one **behaviour change** every installer should read first.

### Behaviour change: `GIT_AUTHORIZED=1` no longer exists

The legacy full bypass — which switched off branch protection, the credential scan and the security-auditor push gate all at once — is gone from `git-mutation-guard.sh`, from the permission allowlist, and from every skill that carried it. Most of its uses were no-ops on verbs the guard never gated (`/monitor-pr`'s checkout and pull), teaching a habit rather than using a mechanism. Its replacement is **`CREDENTIAL_SCAN_BYPASS=1 git commit …`**, which skips the credential scan and nothing else, announces the skip on stderr, is decided per repository, and must lead its segment. It is deliberately not permission-allowlisted: skipping the check that stops secrets reaching a remote should prompt. `SECURITY_AUDITOR_BYPASS` and `NEXUS_KB_WRITE` are unchanged. (#388)

### Features

- **security**: scoped `CREDENTIAL_SCAN_BYPASS` replaces the full bypass (above). The credential scan itself was hardened in the same PR: `-a`/`--all` is now detected in every option position and OR-ed across all commit segments for a repository before the first one is scanned, closing two escapes where a planted key in a modified tracked file committed with exit 0 — both reproduced against the live hook and pinned by regression tests. (#388)
- **validators**: new **C8** — the shipped `configuration.yml` template's copy-paste profiles must use phase names the template itself declares. The per-phase profile said `debug: subagent`; no skill reads a `debug` phase, so the override silently did nothing. POSIX awk on purpose, since gawk's three-argument `match()` exits 2 under mawk. (#388)

### Bug Fixes

- **hooks**: every hook timeout is bounded and the bound is pinned by a test. All seven hooks declared `5000` — seconds, so 83 minutes, worse than the 600 s default. Now 30 s for `git-mutation-guard` and `auto-context`, 15 s for the two Python hooks, 10 s for the rest. The guard's `git ls-remote` is bounded with `timeout` where available, and a timeout **blocks** — "I could not ask the remote" is not "the branch does not exist"; a cancelled hook does not block the tool call, so an unbounded remote turned a protected-branch push into an allowed one. (#388)
- **create-requirements**: optional agents (`archivist`, `product-expert`) are gated on whether the configured artifact path actually resolves, not on whether its key exists. Two live failure modes in this repository: a `requirements` path pointing at a directory that did not exist, so "no similar past work" was returned for a knowledge base that was never there; and `subdir: .` resolving to `.claude` itself, so `product-expert` was sent to mine `settings.json` and `session-state/`. A location that is, or contains, the configuration directory is refused; being inside it (`.claude/work`) is ordinary. (#388)
- **configuration-init**: the legacy-format migration handles a project holding both `configuration.json` and `configuration.yml` (previously planned nothing and the orphan stayed forever); this repository's own orphan is retired. `validate` gained four truthfulness checks (4c artifact-path containment, 2b, 6b, 7) so a config is judged by what it does, not by whether it parses. (#388)
- **validators**: C8 reads through `capture_file` and hands an in-memory string to awk, per the read-guard rule; the G7 single-binding-per-`local` rule and the `${path%/}`-in-a-pattern trap are both documented at the sites that hit them. (#388)
- **docs**: `docs/skills.md` migration count and validate list, `CLAUDE.md` structure tree (C1–C8), the guard header's description of the new prefix, and a test comment that described a `jq -e` guard that was not there. (#388)

### Known and deliberately left

- `Bash(SECURITY_AUDITOR_BYPASS=1 git push *)` remains auto-approved while the removed `GIT_AUTHORIZED` was de-allowlisted; the release skills use it routinely.
- `credential-scan.sh` has no internal time bound, so a very large staged set could approach the 30 s hook timeout, which fails open.
- With several bypassed commits to one repository in a single command the bypass warning prints once per segment rather than once per repository. Cosmetic.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.34.0...v1.35.0

## [1.34.0] - 2026-09-04

## What's Changed

9 commits across 3 merged PRs since v1.33.0: 1 feat, 4 fix, 1 docs, 3 merges. No breaking changes. One skill changes behaviour; one new agent.

### Features

- **pr-review**: severities are now backed by measured reach, and every serious finding gets a second opinion. Each panel finding above minor must count the call sites that reach the defect and name the command; the severity lens refutes an asserted blast radius, and no caller caps a finding at minor. Every finding that survives the panel at critical or important is then handed, in one call, to the new read-only `second-reader` agent as a neutral brief that assumes the finding is wrong. **Opus by default** — the panel's own tier, buying a fresh context and the inverse question; **`--ultra`** (alias `--ultrareview`) runs it on **Fable** for different priors at a higher price. The reader reports the model it actually is. A `does-not-hold` verdict is reported as contested, with the objection, not dropped; a failed dispatch (Fable under Zero Data Retention) is reported as unavailable, never silently re-run elsewhere. The stage reviewed its own PR twice and both runs found defects that shipped fixed (#387, CL-89)
- **agents**: new `second-reader` — a read-only reviewer (Read, Grep, Glob; Opus) whose prompt is the second-opinion discipline: report your model, assume the conclusion is wrong, verify against the sources, count reach before endorsing a severity. Used by `/pr-review`'s new stage and by `/second-opinion`, which no longer dispatches a full-tool `general-purpose` agent restrained only by a prompt line. Agent count 21 (#387)

### Bug Fixes

- **pr-review**: the second-opinion dispatch goes through `parallel()`, so a refused model becomes an `unavailable` report instead of a thrown script and a silent fallback to the classic path (#387)
- **validators**: F4 and F5 report an unsearchable `plugin/` as an enumeration failure instead of judging the ledger and the By Category list against an empty map — the guard F6 already had (#386, CL-88)
- **agents**: `code-reviewer` and `quality-guard` state the reach rule: count callers before claiming impact; an unmeasured blast radius is not a severity (#387)

### Other Changes

- **docs**: ADR-011 distinguishes the frontmatter ban on Fable from a runtime per-call override, naming `/second-opinion` as the first case; the agent-file examples in `docs/components.md` and `docs/agents.md` pin `claude-sonnet-5` instead of a bare alias (#385, CL-87)
- **docs**: ADR-015 census 55 → 56; table headers corrected to 35 skills and 21 agents; presentation Opus sets include `second-reader`

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.33.0...v1.34.0

## [1.33.0] - 2026-09-03

## What's Changed

14 commits across 4 merged PRs since v1.32.0: 3 feat, 6 fix, 5 merges. No breaking changes. One new skill; the rest is validators and CI.

### Features

- **skills**: new `/second-opinion` — hands a conclusion the session has already reached to a *different* model and reports what it says. Builds a neutral brief (the claim, the alternatives rejected and why, primary-source pointers, and the inverse question "what would have to be true for this to be wrong?"), dispatches one agent with a per-call `Task` model override (`fable` by default; `--model fable|opus|sonnet|haiku`), and reports the model the reviewer says it is, the verdict as given, the strongest objection unsoftened, then the session's own response. Changes nothing. Pinned to Opus under ADR-015 (score 9). Verified before building that the per-call override is honoured: probes came back Haiku 4.5, Opus 5 and Fable 5.1 for the three aliases (#384, CL-86)
- **validators**: F5 — CLAUDE.md's hand-written By Category tier list is checked against frontmatter on every `validate.sh` and CI run; the drift #376 caused and #377 fixed by hand now fails (#381, CL-83)
- **validators**: F6 — the 54 hand-written `**Model:**` lines in `docs/skills.md` and `docs/agents.md` are checked the same way, each doc standing alone. With F5 this closes every hand-written tier claim found outside the generated tables (#382, CL-84)

### Bug Fixes

- **ci**: on the self-hosted runner, the review job's sparse checkout of `.github/actions` into the shared workspace outlived the job, and under Debian 12's git 2.39 the next job's `actions/checkout` re-applied it — master validate after #381 failed with `scripts/validate.sh: No such file`. The review job now restores a full checkout on every exit, and every workflow with a root checkout resets sparse state before checking out; a workflow-syntax test pins both (#383, CL-85)
- **validators**: F5 skips a whole parenthesised note (a skill named inside another entry's note was scored as its own entry — a false PASS in one shape, a false FAIL in another), tolerates blank lines and tab indents, and knows `~~~` fences (#381)
- **validators**: F6 closes a component section at the next `##` chapter (a Model line under later prose was credited to the previous component), refuses an empty component map instead of certifying it, and reports an unsearchable `plugin/` as an enumeration failure (#382)
- **validators**: C7 recognises `general-purpose` as a built-in subagent type, alongside `Explore` and `Plan` (#384)

### Other Changes

- **ci**: `tests.yml` runs on changes to `validate.yml` and `claude.yml`, so the workflow-syntax pins on those files are enforced (#383)
- **docs**: ADR-015 census 54 → 55; the F-series bullet in CLAUDE.md now describes F2 as the prohibition it is and F3–F6 as checked-not-generated claims; README project-local skill count corrected to 9

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.32.0...v1.33.0

## [1.32.0] - 2026-09-02

## What's Changed

33 commits across 9 merged PRs since v1.31.0: 2 feat, 10 fix, 5 docs, 1 chore, 1 ci, 14 other (merges). No breaking changes.

### Features

- **models**: seven components re-tiered per ADR-015 — `bug-stub`, `jira`, `load-requirements`, `search-requirements` to Haiku; `architect`, `epic`, `feedback` to Opus. Cheaper on the commands that only fetch and format, better on the ones that make judgment calls. Distribution is now 12 Haiku / 29 Sonnet / 13 Opus (#376, #377)
- **validators**: new F4 check — ADR-015's per-component tier ledger is verified against frontmatter on every `validate.sh` and CI run, so a tier change can no longer leave its recorded reasoning silently stale. Third in the series after F2 (plugin/) and F3 (presentation/) (#378)

### Bug Fixes

- **hooks**: the push gate's blocked-push message told the reader to run an agent that cannot write the file the gate reads, and never named `record-audit.sh`, which can. It now names both steps, anchored to the repository being pushed so it works from a linked worktree (#375)
- **monitor-pr**: a CI failure matching none of the inline patterns is handed to `/troubleshoot` with a banner and a `handed_off` exit, instead of being diagnosed in the loop on a smaller model (#379)
- **monitor-pr**: replied-to comment ids are carried across runs in a ledger that survives cleanup, so the re-run the handoff instructs cannot answer the same reviewer twice. Only `acted` ids are carried; skipped and flagged items resurface for a human. Also fixed: both dedupe filters matched comment ids by substring, and now match exactly (#380)
- **ci**: `claude.yml`'s allowed tools scoped to read-only (#374)

### Other Changes

- **docs**: ADR-015 — a six-axis rubric and 54-component ledger for tier assignment, with the enactment order (frontmatter, validators, then regenerate) that surfaced four stale presentation files on first use (#355)
- **ci**: workflows switched to a self-hosted runner (#373)

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.31.0...v1.32.0

## [1.31.0] - 2026-09-01

## What's Changed

139 commits across 24 merged PRs since v1.30.0: 3 feat, 68 fix, 6 docs, 10 test, 52 other (merges and chore). No breaking changes.

### Features

- **ci**: Claude Code Review is now opt-in via the `claude-review` label instead of running on every push — cheaper, and closes a real prompt-injection surface in the review workflow (#354, #359)
- **validators**: new G7 check — catches shell state (a `$VAR`, a shared-library function, a `$$` temp path, a printed placeholder) read in a Bash fence that never bound it, which cannot survive between Claude Code tool calls. Shipped fail-closed behind an owned gap list while the tree was swept, then the gap list was retired once clean (#357, #358, #360, #361, #362, #364, #366-#370)

### Bug Fixes

- **validators**: closed multiple scanner-precision gaps the G7 sweep surfaced — placeholder quoting (bare/single-quoted), heredoc delimiter collisions, `bash -n` parse coverage on every tagged fence, read-guard failures on `find`/`grep`/`awk` rc-2, and a new structure-tree check (H1-H3) that the `CLAUDE.md` repo tree matches the filesystem (#348, #349, #350, #351, #352, #353, #360, #362, #371, #372)
- **ci**: dropped a `--max-turns` flag on the review workflow that never actually bounded anything — a successful run could still exceed it and fail the check on its own assertion (#370)
- **skills**: third-party text (Jira comment bodies, issue titles) now goes to files instead of shell heredocs, closing an injection surface; one unicode-aware forged-content-marker scanner replaces several ad-hoc ones (#356, #366)
- **hooks**: worktree/branch resolution and multiline-quoted-argument parsing fixes (#363, #365)

### Other Changes

- Local gawk-parity tooling (`scripts/install-local-gawk.sh`) so a dev can reproduce CI's exact awk locally instead of discovering a gawk/mawk divergence only after CI turns red; the G7 fence-scanner's internal text views are now named explicitly with a test pinning that its two coupled read sites stay in sync (#372)
- Docs and internal cleanup across the G-series validator write-up in `CLAUDE.md` and `docs/decisions/`

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.30.0...v1.31.0

## [1.30.0] - 2026-08-27

## What's Changed

161 commits across 44 pull requests since v1.29.0: 6 feat, 75 fix, 12 test, 18 docs, 3 chore, 2 ci, 1 refactor. No breaking changes.

### ⚠️ Read first: the git safety hooks now actually run

Since 2026-04-08 the PreToolUse hooks read a `CLAUDE_TOOL_INPUT` environment variable that Claude Code never sets, so `git-mutation-guard`, `validate-commit` and `audit` saw an empty command in every installation — branch protection, the credential scan, the push audit gate and the commit-message ticket check gated nothing. This release fixes the input contract (hooks read the tool call from stdin) and the guards are live from the first session started after upgrading. Expect: pushes to `main`/`master`/`release/*` blocked, a credential scan on every commit, a push refused without a `record-audit.sh` record, and commits without a ticket key refused. Hook configuration is snapshotted at session start, so restart running sessions to pick it up. — CL-62, CL-64

### Features

- **pr-review**: orchestrated review path — a Workflow-tool script runs three blind per-dimension reviewers (code-reviewer, security-auditor, architect) over the raw diff, then three adversarial challengers with distinct identities verify every finding; falls back to the sequential path when the Workflow tool is unavailable; gate runner and report-path exclusion check shipped in `shared/pr-review/` — CL-40
- **jira**: `/jira create` write verb with the ADR-012 JSON envelope; every write verb names the site by hostname — CL-44, CL-49
- **prompt-defense**: content boundary markers (`ARCHIVED-CONTENT`, `UNTRUSTED-CONTENT`) defined in `shared/prompt-defense.md`; emitted by archivist and `/create-requirements` (Stages 4.1 and 4.6, with a forged-marker scan that fails closed and re-runs on resume); consumed by business-analyst — CL-39
- **validate**: G-series prompt shell-safety validator for the bash fences inside skill and agent prompts — CL-53, CL-61
- **release**: release skills advertise their arguments where they are read — CL-28

### Bug Fixes

Hooks (all plugin installs):
- **hooks**: read the tool call from stdin; fail closed on empty or unparseable input, a missing `command`, a truncated contract file, an absent `jq`, or a credential scanner that cannot run (previously fail-open); macOS bash 3.2 `mapfile` and empty-array fail-opens — CL-62
- **hooks**: gate `git commit`/`git push` anywhere in a compound command — `cd x && git push`, `nice git push`, `/usr/bin/git`, `git -c`/`-C`/`--no-pager`, `bash -c "git push"`, `eval`, subshells, `$( )`, backticks, spliced quotes, a `#` inside a commit message; bypass flags apply only to the segment that carries them; `--dry-run` exempt; `GIT_SSH_COMMAND` with a space refused; PATH-independent — CL-64
- **validate-commit**: parse quoted, heredoc, `-am` and `--message` commit messages (the previous regexes had never read a real subject); refusal text on stderr — CL-62

Prompt-injection defense:
- **agents**: prompt-defense reference for the second-order fleet, git-operator, test-writer, playwright-engineer — CL-39, CL-50
- **skills**: prompt-defense for `/load-context`, `/load-requirements`, `/search-requirements`, monitor-pr's two ingestion points — CL-38, CL-42, CL-48
- **archivist**: mark KB-sourced blocks and scan stored content for injected markers before archiving — CL-39
- **monitor-pr**: dedup CI-log injection flags per run/job; prescribed reason string — CL-45, CL-46

Shipped prompts that could not have run as written:
- **skills**: shell variables and sourced functions do not survive between Bash tool calls — 291 cross-block reads across 18 skills fixed by in-block re-derivation or a printed placeholder (`<WORK_DIR printed above>`); monitor-pr no longer keys its runs file on a PID that is new in every call; work-status resolves brainstorm sessions correctly — CL-60
- **report-issue**: the secret-scan gate now scans and publishes the same bytes in the same call; draft kept under `.claude/report-issue/` with `umask 077`, symlink refusal, `set -C`, removed after publish — CL-60
- **prompts**: every `cd "$VAR"` guarded against an empty value; every `git commit`/`push` leads its block — CL-53
- **skills**: user free text (titles, categories, summaries, PR bodies) travels through files, never command lines; pr-review builds its payload with `jq --rawfile` so PR content cannot inject an `event` — CL-57
- **storage**: one strict rule gates knowledge-base writes; configured path fragments are contained (`..`, shell metacharacters refused); `/add-product-knowledge` reports a skipped write instead of silently proceeding; `/rebuild-index` states both storage types and bounds backups — CL-32, CL-35, CL-51, CL-52 (ADR-014)

Validators and tests:
- **validators**: a failed read is an I/O error, never a verdict about content or a silent pass (`lib/io.sh`, stdout-only reporting, a sweep test that makes one file of each kind unreadable per validator) — CL-54
- **validators**: C3 no longer reads every backticked word as an agent name; C5b/C5d control gaps closed; presentation and plugin tier-claim drift checked — CL-36, CL-37, CL-39, CL-58
- **tests**: assertions observe the exit code; SIGPIPE no longer inverts contains-assertions — CL-34

CI:
- **ci**: Tests matrix collapsed to one job (~24 → 3 billable minutes per run), superseded runs cancelled, healthcheck weekly instead of per-PR, every job bounded by a timeout, silent review skips made visible; Node 20 actions retired — CL-41, CL-47, CL-55, CL-56, CL-59

### Other Changes

- ADR-012 (Jira create envelope, success and failure), ADR-014 (artifact resolution strictness), diagram-design skill assessment — CL-44
- Stale work session state reconciled — CL-21

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.29.0...v1.30.0

## [1.29.0] - 2026-08-26

## What's Changed

14 commits: 2 feat, 4 fix, 2 test, 2 docs, 2 chore. No breaking changes.

One security control and one CI cost fix. `business-analyst` was the only agent in the requirements pipeline with an ingestion surface and no prompt-injection framing — nine peers already carried it — so knowledge-base content reached requirements synthesis with no instruction to treat it as untrusted. This release closes that, and gives the check enforcing it its first automated coverage.

### Features

- **agents**: `business-analyst` now carries the canonical prompt-defense treatment — CL-33

  The blockquote names all three ingestion surfaces, not just the upstream agent's output: archivist SEARCH results, other agents' context-directory findings, and files read directly from a matched ticket's archived directory. The instruction at the third of those previously said to cite matched-ticket content "as confirmed", an elevated-trust framing applied to the least-trustworthy input; it is now a four-branch decision (verifies / contradicts / cannot be checked / carries a directive) with an explicit precedence rule.

- **validators**: `business-analyst` registered in the C5b ingestion list, and the eligibility rule written down at the enforcement point — CL-33

  No document previously defined what makes an agent an "ingestion agent", which is why second-order consumers were never considered. The rule now states both branches and cites the correct basis for each: the provenance-persistence rule governs pass-through only, while a direct knowledge-base read is first-order. The check logic itself is unchanged.

### Bug Fixes

- **validators**: C5b emits the roster its loop actually iterates, so a runtime change to the agent list can no longer disarm the check silently — CL-33
- **agents**: the failing-verification branch no longer instructs reproducing untrusted assertions into work-state, which the provenance rules forbid — CL-33
- **agents**: the knowledge-base read is now constrained beneath the requirements-repository root; the path arrives via another agent's output and was previously unbounded — CL-33
- **validators**: corrected a rule citation that named a rule which does not exist, and a header severity that described a blocking check as advisory — CL-33

### Tests

- **validators**: new C5b coverage — 10 tests where there were none, verified by mutation rather than by passing: reference stripped, agent dropped from the list, agent name removed from the failure message, loop short-circuited, failure downgraded to a warning, and failure line indented (which defeats the aggregator's column-anchored count while the test still catches it) — CL-33

### Other Changes

- **ci**: Claude review and healthcheck no longer run on every push to an open pull request — SKILLS-000

  Both triggered on `synchronize`, so an eight-commit branch bought eight full Claude reviews. That exhausted the Actions budget and CI went dark for five days, taking the v1.28.0 plugin publish with it. They now run on `[opened, ready_for_review]`, with a `paths-ignore` for work-directory artifacts. The deterministic gates (`validate`, `tests`) still run on every push, so per-push safety is unchanged — only the advisory LLM signal moved to once per pull request.

- **plugin**: the untrusted-data guideline now covers agents that only synthesize another agent's already-ingested output — CL-33
- **docs**: requirements triad and design-review record for CL-33

### Known Gaps

Tracked, not fixed here:

- The ingestion check is an unanchored substring match, so a reference inside a code fence satisfies it. A test locks this in as documented behaviour rather than leaving it implicit — CL-39
- A renamed or deleted agent file degrades to a warning rather than a failure, leaving the build green — CL-39
- Wording assertions cover `business-analyst` only; the other nine ingestion agents remain substring-only — CL-39
- Four further agents meet the newly written eligibility rule and are not yet listed — CL-39
- Two higher-privilege knowledge-base readers render archived content into the main orchestrating context with no untrusted-input notice — CL-38

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.28.0...v1.29.0

## [1.28.0] - 2026-08-26

## What's Changed

38 commits since v1.27.1: 2 feat, 12 fix, 6 chore, 7 docs, 4 test, 1 refactor, 1 ci. No breaking changes.

### Features

- **implement**: two archive trigger points with fail-closed consent — CL-27
- **scripts**: generate model-tier doc regions from frontmatter — CL-5

### Bug Fixes

- **implement**: branch on the archivist's actual outcome, not on having dispatched it — CL-27
- **implement**: address QA findings — broken opt-out, missing state write, misplaced publish — CL-27
- **skills**: close the same bypass defect in rebuild-requirements-index — CL-27, SEC-1, SEC-2, SEC-6, SEC-7
- **agents**: write index entries with the full template schema — CL-27
- **agents**: replace the index entry by identifier on re-archive — CL-27
- **agents**: anchor relative requirements-KB paths to the project root — CL-27
- **agents**: branch archivist STORE on storage type, no bypass push for directory KBs — CL-27, SEC-1, SEC-2, SEC-4
- CL-27: close the terminal skeptic's 8 gates — AC-1, SEC-3
- **scripts**: harden temp files, name gate and fence tracking — CL-5, CWE-377
- **scripts**: close truncation path and generate per-skill Model lines — CL-5, CL-26
- **presentation**: add quality-guard to the Opus agent listings — CL-5
- **scripts**: address security review findings in the generator — CL-5

### Other Changes

- **config**: enable Jira write operations for this repo — CL-5
- **skills**: delegate archive commit/push mechanics to archivist STORE (refactor) — CL-27
- **validate**: trigger on docs/** and the tier generator (ci) — CL-5, ADR-011
- Test coverage: config artifact backfill comparison, implement archive-offer delegation/consent, archivist storage-type STORE branch, tier-region freshness gate (F1) — CL-27, CL-5, CL-26
- Docs: requirements-KB directory-type store semantics (ADR-013), archive trigger points, work-session records for CL-27 and CL-5 — CL-27, CL-5, ADR-012, ADR-013
- **skills**: drop model-coupled capability claims from plugin prose — CL-5, SKILLS-060, SONNET-5

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.27.1...v1.28.0

## [1.27.1] - 2026-08-19

## What's Changed

8 commits since v1.27.0: 3 fixes, 1 test, 1 docs, 1 chore (plus 2 merge commits). No new features and no breaking changes. This is a correctness patch covering two tickets — CL-29 (`review_plan` phase config drift) and CL-31 (AskUserQuestion option-cap compliance).

### Bug Fixes

- **skills**: recognise the `review_plan` phase in `/configuration-init` — CL-29
- **templates**: complete the phase list and drop a false claim — CL-29
- **skills**: keep AskUserQuestion option lists within the 4-option cap — CL-31

### Tests

- **validators**: add A7 guard against over-cap AskUserQuestion blocks — CL-31

### Other Changes

- **work**: requirements triad, QA records and follow-up ledger — CL-29
- **work**: final state, manifest and cost summary — CL-29

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.27.0...v1.27.1

## [1.27.0] - 2026-08-17

## What's Changed

1 commit since v1.26.1 (1 feat, squash-merged from PR #294), no breaking changes. This release lands CL-22: a scope-contract hardening pass across `/create-requirements`'s deep-dive pipeline plus new requirements-run telemetry.

### Features

- **create-requirements**: add an explicit "don't re-derive `context-builder`'s discovery inventory" contract to five deep-dive roles (`architect`, `aws-architect`, `integration-analyst`, `security-requirements`, `archivist`) at both the persistent agent-definition and per-invocation dispatch-prompt layers; instrument Stage-3 exit with a `requirements-telemetry.md` record (spawn count and model tier per role); extend `scripts/cost-report.sh` to discover, attribute, and subtotal both `/implement`'s and `/create-requirements`'s telemetry, with added input-sanitization hardening — CL-22

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.26.1...v1.27.0

## [1.26.1] - 2026-08-16

## What's Changed

14 commits since v1.26.0, all documentation (13 `docs` + 1 merge commit), no breaking changes, no new features. This release lands CL-26: a documentation alignment audit correcting drift between the plugin's shipped behavior and its published docs.

### Documentation

- **configuration**: document the Jira write-flag's ADR-012 link, add the full 7-phase team-mode table (replacing a stale single-skill claim), fix the worktree-isolation affected-skills list
- **installation**: fix installed-component counts (hooks, templates, skills) and the team-mode claim to match configuration.md
- **agents**: narrow `git-operator`'s documented scope to match ADR-007 (merge conflicts, complex rebases, large-range PR body authoring only — not routine commit/push/PR); correct the `git-mutation-guard.sh` enforcement description (it only actually gates `git push` and `git commit`); clarify `GIT_AUTHORIZED=1`'s two sanctioned narrow uses
- **skills**: redraw the skills-to-agents diagram to cover all 34 shipped skills (previously showed 11); remove stale `git-operator`-delegation claims from 5 skill entries and an example sequence diagram; add the missing ADR-012 link on the `/jira` entry; fix a mermaid render error (unquoted node labels) that had silently broken the diagram
- **implementation-plan**: mark the pre-marketplace install plan as a historical record, superseded by the native plugin marketplace install path
- **readme**: refresh the "Last Updated" date, list all custom-addition directories (`hooks/`, `shared/`, `templates/`)

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.26.0...v1.26.1

## [1.26.0] - 2026-08-16

## What's Changed

12 commits: 4 feat, 2 fix, 3 test, 1 docs, 2 unscoped. No breaking changes.

### Features

- **configuration**: explicit `jira.enabled` master opt-out (gates acli calls in both read and write paths) + `implement.playwright_scoping.default` to pre-set the Playwright auto-include decision — CL-23
- **create-requirements**: auto-seed feature description from a loaded Jira ticket — CL-15
- **implement**: add Playwright scoping question before E2E test generation — CL-14
- **implement**: add Phase 3.2b deviation checkpoint (plan-vs-diff sanity check after each chunk commit) — CL-11

### Bug Fixes

- **update-context**: propagate lock-subshell failure in Step 5's state.json write instead of silently reporting success — CL-24
- **work-status**: serialize state.json/manifest writes with flock to prevent races with concurrent hook writes — CL-12

### Other Changes

- CL-21: handle multi-ticket meetings, draft requirements, ADF text
- Remove `install.sh` / `uninstall.sh` and purge all references (native plugin install is now the only path) — CL-8
- Add Layer 1 and Layer 2 test coverage for `context-builder`, `refactorer`, and `database-analyst` agents — CL-9
- docs(full-cycle): remove ticket references from mermaid diagram nodes, keeping them in the surrounding prose — CL-25

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.25.0...v1.26.0

## [1.25.0] - 2026-08-16

## What's Changed

1 commit (squash-merged PR #279): a new feature in the `/jira` skill. No breaking changes.

### Features

- **jira**: `/jira KEY-123` now renders real Atlassian Document Format (ADF) ticket descriptions as plain text (paragraphs, bold/italic/code/strike marks, headings, bullet/ordered lists, code blocks, blockquotes, tables) instead of a fixed `"(rich-text content — not rendered here)"` placeholder — most Jira Cloud tickets store descriptions as ADF by default, so this was previously the common case. Malformed or unrecognised ADF shapes still fall back to the placeholder rather than failing the whole read. — CL-20

### Hardening

- Recursion depth in the new ADF renderer is capped (50 levels, truncates rather than recursing further) against pathologically nested ticket content, and the type-confused-input path is wrapped so a malformed field degrades safely instead of crashing `/jira`'s view operation.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.24.0...v1.25.0

## [1.24.0] - 2026-08-15

## What's Changed

2 commits: 1 feat, 1 docs. No breaking changes.

### Features

- **jira**: extend `/jira` to opt-in write operations (comment, transition, assign/unassign) — CL-18

### Other Changes

- **claude-md**: add Response Style guideline — CL-19

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.23.2...v1.24.0

## [1.23.2] - 2026-08-15

## What's Changed

7 commits: 6 docs, 1 ci. No features, fixes, or breaking changes — this release consolidates documentation and CI housekeeping from the CL-1 framework-simplification audit and TODO bookkeeping.

### Other Changes

- **docs**: CL-1 framework-simplification audit decision list (#273)
- **docs(todo)**: file pending items to Jira, fix stale Completed bookkeeping (#274)
- **docs(todo)**: trace healthcheck Mode 2 to the tool denials (#272)
- **docs(claude-md)**: add feedback, presentation and tests/storage to the tree (#271)
- **ci(healthcheck)**: make a green run imply a report exists (#270)
- **docs(skills)**: add meeting to the Opus tier table (#269)
- **docs(todo)**: file healthcheck green-when-no-signal defect (#268)

**Full Changelog**: https://github.com/nexus-a1/claude-skills/compare/v1.23.1...v1.23.2

## [1.23.1] - 2026-08-02

Patch release. **Repository tooling only — the distributed plugin payload is unchanged from v1.23.0.**

## Fixed

**CI healthcheck ran with no shell-quality coverage and a permanent false score deduction** (#267)

SKILLS-071 (#260) made `scripts/validate.sh` the deterministic Tier D of the CI healthcheck but did not carry over that job's environment. `shell-quality.sh` degrades to `[WARN] … skipping shell-quality checks` when `shellcheck` is absent, and the healthcheck job never installed it — so every CI healthcheck ran with **zero D1 coverage** while taking a standing −2 on its headline Tier D score for an environment gap rather than a repository defect. A false deduction, in the job whose whole purpose is trustworthy signal. `validate.yml` had installed shellcheck for this exact reason since #253.

**The healthcheck had no CI trigger on its own definition** (#267)

Neither `.claude/skills/healthcheck/**` nor `.github/workflows/healthcheck.yml` appeared in the workflow's `paths` filter. A change to the skill body — which *is* the check definition — or to the tier rules and report format carried in the workflow prompt shipped with no CI signal at all. `tests.yml` has carried an explicit self-trigger against this precise silent-skip failure since SKILLS-072; the job that grades the repository lacked it. Both entries added.

`scripts/**` was deliberately excluded from the trigger: Tier D is `scripts/validate.sh`, already gated deterministically by `validate.yml` on every validator edit, so triggering a paid LLM run there would buy duplication only.

## Notes

Closes the SKILLS-071 `TODO.md` entry, whose closeout task was never performed — it still read *In progress* after #260 merged, and closing it is what surfaced both gaps above.

**Full changelog:** https://github.com/nexus-a1/claude/compare/v1.23.0...v1.23.1

## [1.23.0] - 2026-07-31

## What's Changed

2 commits: 2 feat. No breaking changes.

### Features

- **meeting**: meeting records are now written to `$MEETINGS_DIR/{YYYY-MM-DD-HHMM}-{slug}/` instead of `$MEETINGS_DIR/{slug}/`, so a plain directory listing sorts chronologically and recurring meetings are distinguishable without opening each one. Meetings recorded before this format keep their bare `{slug}` directory names permanently — nothing is renamed, moved, or migrated. Lookups still accept a bare slug and resolve to the newest match, or a full directory name. Directory resolution moves into a new shared library (`shared/meeting/resolve-meeting-dir.sh`) covered by shellcheck and 34 new tests — SKILLS-077

  Two behaviour changes worth noting for existing users:
  - Resuming a meeting whose newest match is already **wrapped** now warns and asks whether you meant to start a new occurrence, rather than silently reopening a finished record.
  - Re-entering a dropped live session continues the same record instead of creating a second directory for it.

- **configuration-init**: adds a `location-rename` migration verb. Configs generated before SKILLS-074 call the shared storage location `team-repo`, while the shipped template has always called it `team-knowledge`. Backfill matched a template artifact's location against the keys defined in the target config, so every team-located artifact was silently skipped and `validate` named a migration that then refused to run. The rename and the backfill it unblocks now land in one run. A config defining *both* names is reported and skipped — that is a merge, not a rename, and picking a winner would discard a definition — SKILLS-075

### Other Changes

- `plugin/shared/meeting/` is registered in the D1 shellcheck target list, so the new shared library is statically checked in CI.
- Corrects a stale path in `shared/meeting-schema.md`, which still documented the pre-SKILLS-069 `$WORK_DIR/meetings/{slug}/` location.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.22.0...v1.23.0

## [1.22.0] - 2026-07-31

## What's Changed

One ticket (SKILLS-074), squashed into a single commit across 21 files. No breaking changes. Existing configurations are not modified by upgrading; the changes affect newly generated configs and add an opt-in migration.

`/meeting` was writing artifacts beside the project instead of inside the configured storage directory. The cause was not in `/meeting` — `/configuration-init` listed the artifact types from memory in six separate places, all of which had drifted, and none of which mentioned `meetings`. A configuration missing an artifact falls back to a guessed path, which is silently wrong whenever the project's local storage base is not the conventional `.claude`, or whenever the artifact belongs in a shared team location.

All six sites now read the artifact catalog live from `plugin/templates/configuration.yml`, which becomes the single source of truth.

### Features

- **configuration-init**: new `artifact-backfill` migration verb — `/configuration-init migrate` now detects artifacts the current template defines but your configuration is missing, and adds them behind the existing confirmation gate. An artifact whose storage location is not defined in your config is skipped with a warning rather than written, so migration cannot introduce a dangling reference — SKILLS-074
- **configuration-init**: `/configuration-init validate` reports a warning naming each artifact present in the template but absent from your configuration, so drift is caught immediately instead of surfacing later as a misplaced file — SKILLS-074
- **config**: new shared library `plugin/shared/config/artifacts.sh` for reading the template's artifact catalog and for migration write-safety — SKILLS-074

### Bug Fixes

- **configuration-init**: the setup wizard generates every artifact the current template defines, and creates a directory for each locally-stored one. Previously both lists were hardcoded and stale — SKILLS-074
- **configuration-init**: `migrate` never loaded the project's configuration, so `resolve_artifact` was called as an undefined function with its error silenced and a hardcoded default substituted. Any project with a customized work location was migrating against the wrong directory, with no symptom — SKILLS-074
- **configuration-init**: `validate` had the same gap, which is why the missing-artifact check could not previously be implemented where it belongs — SKILLS-074
- **configuration-init**: migration backs up each file at most once per run. Previously every verb wrote `<file>.bak-<timestamp>` with a single per-run timestamp; once two verbs could target `configuration.yml` in the same run, the second would have overwritten the first verb's backup with an already-rewritten intermediate — SKILLS-074
- **configuration-init**: migration now verifies the available `yq` preserves comments before rewriting, and refuses with an explanation otherwise. The installation docs suggest `apt install yq`, which on Debian/Ubuntu installs python-yq — a jq wrapper that does not round-trip comments — SKILLS-074
- **tests**: the shared test harness reported a test as passing whenever its final assertion passed, regardless of earlier failures, which silently disarmed multi-assertion tests across every suite — SKILLS-074

### Behavior Changes

- **configuration-init**: the wizard now writes the shared storage location under the key `team-knowledge` rather than `team-repo`, matching the shipped template, `plugin/CLAUDE.md`, and the wizard's own prompt text. Existing configurations are untouched and continue to work. Configurations generated by earlier versions retain `team-repo`; see nexus-a1/claude#264 for the tracked consequence.

### Other Changes

- New `tests/configuration-init/` suite — 103 tests across 6 files, covering the artifact catalog, migration write-safety, wizard output, and the skill's structural contract
- `plugin/shared/config/` registered with the D1 shellcheck validator
- `CLAUDE.md` structure tree and D-series description updated

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.21.0...v1.22.0

## [1.21.0] - 2026-07-30

## What's Changed

1 commit since v1.20.0: 1 feat, no breaking changes. This release makes the `/jira` work-item key optional, behind a mandatory confirmation gate.

### Features

- **jira**: make the work-item key optional, gated on explicit confirmation — SKILLS-073

  Invoked bare, `/jira` now proposes a work-item key from four signals — the current branch, the active work session, recent commit subjects, and the conversation — and reads only what the user explicitly confirms. No flag skips confirmation, and neither does unanimous agreement between signals.

  The typed-key path is unchanged, including for typos: inference fires only when `$ARGUMENTS` is empty, so `/jira PROJ-12X` still prints usage rather than guessing. `/jira` remains strictly read-only.

  Adds `plugin/shared/jira/key-inference.sh` (self-collecting, so the skill needs only `AskUserQuestion` added to its grants) and 50 hermetic tests.

  Supersedes the decision closed in SKILLS-070 (OQ-3 / AC-3.5). Of its two objections, the first is answered — nothing is silent, since confirmation is mandatory and shows the source text a key came from — and the second, that this re-adds an interactive tool grant removed on minimum-grant grounds, is accepted as a cost rather than refuted.

### Other Changes

- **ci**: fix D1, which had never actually run shellcheck — `shell-quality.sh` warns and skips without the tool, and `validate.yml` ran the validators without installing it.

### Known Limitations

- The confirmation gate is enforced by `SKILL.md` prose only. `invoke_claude()` in the test harness is a stub, so six acceptance criteria are graded by review rather than CI. This was declared in `spec.md` before implementation.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.20.0...v1.21.0

## [1.20.0] - 2026-07-28

## What's Changed

3 commits: 1 feat, 1 refactor, 1 ci. No breaking changes.

A new read-only Jira skill, plus two fixes to CI trustworthiness — a self-assessment that was reporting false criticals, and a test runner that silently skipped 16 test files.

### Features

- **jira**: add read-only `/jira` skill via the Atlassian CLI — SKILLS-070

  Read a work item and its recent comments from the terminal. Strictly read-only; every result is labelled with the Jira site it came from. Requires `acli` installed and authenticated.

  Write verbs are deliberately unimplemented: `acli` returns exit 0 even when a write fails completely, and its success-response shape has not been verified against a live instance, so a wrongly-reported success could mean a duplicate public comment or a ticket moved to the wrong state. The v2 design is specified and blocked on five observations recorded in `TODO.md`.

### Changes

- **healthcheck**: deterministic backstop for LLM-graded checks — SKILLS-071

  The CI healthcheck graded all 22 of its checks by having a model read files by hand, with no mechanical verification and no requirement to cite evidence, yet any check could emit a critical. It reported a skill as absent from `CLAUDE.md` across three consecutive commits while a deterministic validator checked the same property and passed in the same run.

  Split into two tiers: `scripts/validate.sh` is the only tier permitted to emit FAIL; judged checks are capped at WARN, must cite `file:line` plus the verbatim line, and a judged claim contradicting a deterministic PASS marks the run untrustworthy. Adds two new validator checks — `C6` (skill/agent listing across docs and `CLAUDE.md`) and `C7` (phantom agent references) — which mechanize the coverage the hallucinating check had no deterministic equivalent for.

- **tests**: discover test suites instead of listing them — SKILLS-072

  `tests.yml` registered suites by explicit allowlist, so a suite on disk but absent from the workflow produced no CI signal at all — it did not fail, it never ran, and nothing reported the omission. Three suites were in that state, including the tests for `credential-scan.sh` and `git-mutation-guard.sh`.

  A `discover` job now enumerates `tests/*/` and feeds a matrix, so adding a suite means adding the directory. Test coverage in CI goes from 27 of 43 files to 43 of 43.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.19.0...v1.20.0

## [1.19.0] - 2026-07-28

## What's Changed

5 commits: 1 feat, 1 fix, 3 docs. No breaking changes.

The headline change is that `meetings` and `brainstorms` are now first-class artifact types, resolved from `.claude/configuration.yml` like every other artifact instead of being written inside the work session store.

### Upgrade notes

**Where meetings and brainstorms are written has changed.** Artifacts are meant to be siblings under the storage location root (`locations[<name>].path` + `subdir`). Two skills did not honour that:

| Artifact | Before | After |
|---|---|---|
| `meetings` | `<location>/work/meetings/` | `<location>/meetings/` |
| `brainstorms` | `<location>/work/{slug}/` | `<location>/brainstorm/{slug}/` |

**No configuration change is required.** The resolver falls back to `location: local` plus the default subdir, so both resolve correctly even when absent from an existing `configuration.yml`. A `meetings` key is now documented if you want to override it.

**Existing records stay reachable.** Every reader falls back to the previous location, and a session or meeting found there is read, resumed, wrapped, and updated **in place** — nothing is moved automatically. If you prefer the new layout, move the directories yourself and run `/rebuild-index brainstorms`.

### Features

- **skills**: `/work-status --brief` — a narrative digest of active work sessions instead of the table view (#246)

### Bug Fixes

- **storage**: resolve `meetings` and `brainstorms` as first-class artifact types (#258) — SKILLS-069

  `/meeting` hardcoded `$WORK_DIR/meetings`, and `/brainstorm` wrote sessions into `$WORK_DIR` while upserting them into the *work* manifest using the work schema. The `brainstorms` artifact key was therefore documented but never written by anything, and `/load-context` read a directory that was always empty.

  Also fixed in the same change:
  - The brainstorms manifest schema could not represent an in-flight session (it had no `status` or `current_phase`), which is why the work schema was used instead. It now carries session fields alongside the catalog fields.
  - `/rebuild-index brainstorms` omitted `status` entirely. Because a null status satisfies both `!= "completed"` and `!= "promoted"` in jq, a rebuild made every brainstorm ever created reappear as resumable — including promoted ones.
  - `/resume-work`, `/work-status`, `/load-context` and `/create-requirements --from-brainstorm` now read both the new and legacy locations, and write back to whichever one owns the session.

### Other Changes

- **claude-md**: sync the repository structure tree with the files on disk — `plugin/shared/` was missing 6 files, `docs/workflows/` the `meetings/` subdirectory, and `tests/` listed 4 of 12 entries (#256)
- **todo**: split tier-assignment governance out of the SKILLS-068 drift-prevention item after an architect/quality-guard plan review, and record a live docs-vs-frontmatter drift instance (#255)
- **todo**: extend the generated-tables item to cover the `CLAUDE.md` structure tree (#257)

### Testing

New `tests/storage/` suite (17 tests), wired into CI as a `storage-tests` job:

- `01-artifact-resolution.test` — artifact path resolution across defaults, custom location paths, explicit subdir overrides, absolute second locations, and workspace anchoring from a subdirectory. Two tests assert the core invariant that artifacts resolve as **siblings, never nested**; verified to fail against the pre-fix behaviour rather than merely pass against the fix.
- `02-manifest-filters.test` — the jq filters that decide which sessions are actionable, plus the producer contract they depend on (a status-less manifest defeats the filter entirely).

CI test triggers now include `shared/resolve-config.sh`, `shared/manifest-schema.md`, and the six skills these paths flow through.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.18.1...v1.19.0

## [1.18.1] - 2026-07-26

## What's Changed

2 commits: 1 feat, 1 docs. No breaking changes.

**No user-facing changes.** Nothing under `plugin/` was modified, so the installed plugin is identical to v1.18.0. This release tags maintainer tooling that prevents a class of bug from reaching future releases. Installers can skip it.

### Repository Tooling

- **validators**: enforce pinned model IDs via a model catalog — SKILLS-068 (#253)

  Model assignments had drifted twice without CI noticing. SKILLS-060 left 9 components on `claude-opus-4-8` after Opus 5 shipped (fixed by hand in #250), and `/meeting` shipped in v1.18.0 on the bare alias `model: opus`, caught only by a manual pre-release read (#252). Both slipped through because the A3/B5 validators asked *"does this look like a model field?"* rather than *"is this the model we intend to ship?"* — the `claude-opus-*` glob matches every Opus ever released, and bare aliases were whitelisted outright.

  `scripts/model-catalog.sh` is now the single source of truth. Both validators source it and accept only current IDs; superseded, retired, policy-excluded, alias, and unknown values each fail with a distinct actionable message. Moving an ID from `CURRENT` to `SUPERSEDED` turns CI red on every component still declaring it, and that failure list is the maintainer's work queue.

  `validate.yml` now also triggers on `scripts/model-catalog.sh` — without it, editing the catalog (the forcing action itself) would not have fired CI.

- **docs**: document `/work-feedback` and `/work-issue`, fix project-local counts — SKILLS-068 (#254)

  Both skills existed on disk, fully formed and user-invocable, but appeared in no documentation. `README.md` claimed 3 project-local skills, `CLAUDE.md` claimed 4, and 6 exist. All three sources now agree with the filesystem.

### Decisions

- **[ADR-011](https://github.com/nexus-a1/claude/blob/v1.18.1/docs/decisions/011-model-version-bump-policy.md)** — pinned model IDs enforced by a validator-sourced catalog.

  Records why component frontmatter must pin an exact ID rather than an alias (an alias silently re-points for already-installed users, outside the release cycle), why `claude-fable-5`/`claude-mythos-5` are excluded by policy (they require 30-day data retention and return 400 for Zero-Data-Retention orgs, and frontmatter ships one static string to everyone), and why project-local skills under `.claude/skills/` are exempt by decision rather than omission.

  Scope-limited: it governs *which ID* a component may declare, not *which tier* it belongs in. The tier rubric remains open work.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.18.0...v1.18.1

## [1.18.0] - 2026-07-26

## What's Changed

5 commits: 1 feat, 3 chore, 1 docs. No breaking changes.

This release adds the `/meeting` skill and completes the model-tier move to Opus 5.

### Features

- **skills**: add `/meeting`, a live meeting-capture pipeline — SKILLS-000 (#248)

  Capture notes as a meeting happens while background probes ground each topic against the Product Knowledge Base and the live codebase, surfacing findings inline without stalling capture. On wrap it emits two distinct documents — a shareable summary and a technical changes/risks doc — as Markdown plus printable HTML under `$WORK_DIR/meetings/{slug}/`. Supports live, one-shot (`--file`/`--dir`), `--resume`, `--wrap`, and `--lite` modes.

  Ships two new shared components:
  - `shared/meeting-schema.md` — the meeting record and document schema
  - `shared/render-doc-html.sh` — zero-dependency Markdown/HTML → self-contained printable HTML. Uses pandoc when present, otherwise falls back to a caller-authored HTML body, so no pandoc/LaTeX/headless-browser install is assumed.

### Other Changes

- **models**: bump Opus 4.8 → Opus 5 across skills and agents — SKILLS-068 (#250)

  Repins the 9 components that were on the superseded `claude-opus-4-8`: agents `business-analyst`, `code-reviewer`, `quality-guard`, `security-auditor`, and skills `brainstorm`, `create-proposal`, `create-requirements`, `implement`, `troubleshoot`.

- **models**: pin `/meeting` to `claude-opus-5` — SKILLS-068 (#252)

  `/meeting` shipped in #248 carrying the bare alias `model: opus`, which matched neither the #250 sweep nor the A3 validator glob. Every shipped skill and agent now uses a pinned model ID.

- **todo**: track deferred model-version drift prevention — SKILLS-068 (#251)

  Records the drift-prevention work deferred out of #250: a model catalog as single source of truth, validator hardening to fail on superseded IDs, CI trigger coverage for `.claude/**` and `docs/**`, and generated tier tables with a drift check.

- **todo**: file the `/work-status` `updates[]` lock race — SKILLS-000 (#249)

  `/work-status --update` writes `state.json` without the `flock` guard `/update-context` uses, so a concurrent `auto-context.sh` hook write can drop an `updates[]` entry. Narrow window; filed as correctness hygiene.

### Documentation

- New workflow guide at `docs/workflows/meetings/README.md`; `/meeting` added to `docs/skills.md` and the workflows index.
- Skill count updated 31 → 32 across `README.md`, `CLAUDE.md`, and `docs/installation.md`.

### Validation

`scripts/validate.sh` — 302 passed, 0 failed. No new warnings.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.17.0...v1.18.0

## [1.17.0] - 2026-07-19

## What's Changed

1 commit since v1.16.8 (1 feat). No breaking changes. A minor release that makes `/update-documentation` session-aware, so doc updates can reflect decisions discussed during a session — gated by whether the code actually implements them.

### Features

- **skills**: make `/update-documentation` Phase 1 session-aware (#245) — a new step 1.5 folds solutions discussed and agreed during the session into the doc-update scope, sourced from the current conversation and, on a `feature/<ticket>` branch, from that ticket's `state.json` `updates[]` (the notes `/update-context` persists). Every candidate passes a mandatory **code-confirmation gate**: it is documented only when the diff/working tree actually implements it. Discussed-but-not-implemented items (rejected, deferred, hypothetical) are surfaced in the summary and never documented — the code stays the arbiter. The 1.5 block is self-contained (resolves `WORK_BASE` inline) and validates the branch-derived ticket id before path use.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.16.8...v1.17.0

## [1.16.8] - 2026-07-14

## What's Changed

4 commits since v1.16.7 (3 fix, 1 test). No breaking changes. A KB-integrity and framework-correctness maintenance release hardening the git-backed knowledge-base write path, the doc-writer agent boundary, and the `/update-documentation` skill.

### Bug Fixes

- **kb**: sanctioned git-write pattern + default-branch helper — the KB-write pattern now works correctly under `git-mutation-guard.sh` (commit and push each lead their own Bash call so the credential scan and bypass WARNs engage; branch resolved inline in the push), a 3-tier `_default_branch()` resolver (symref → `ls-remote` → `master`) that no longer crashes release scripts on an offline remote, an explicit credential scan on the manifest-rebuild loop, and `NEXUS_KB_WRITE`/`SECURITY_AUDITOR_BYPASS` honest logged bypasses (#241, SKILLS-067)
- **skills**: `/update-documentation` assessment remediations — work-dir resolution via `resolve_artifact`, guarded git context, single Task stub, skip-condition ordering, scoped lead fixes (1 P2, 4 P3) (#244)
- **agents**: doc-writer git boundary + `Edit` tool + team-mode completion fallback — doc-writer now declares it has no git access (caller commits), gained `Edit` for targeted doc changes, and `/update-documentation` uses output-file existence as the completion signal (#242)

### Tests

- **skills**: add `test-team-task-tools` Layer 2 test + ADR-010 — empirically confirms no subagent receives task tools in this harness, so teammate completion must key on output files, not `TaskUpdate` (#243)

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.16.7...v1.16.8

## [1.16.7] - 2026-07-12

## What's Changed

1 commit: 1 docs fix. No breaking changes.

### Documentation

- **skills**: fix stale git-operator delegation claims — SKILLS-066

The narrow-git-operator policy (mutations run inline under `git-mutation-guard.sh`; `git-operator` only for merge conflicts, complex rebases, and large-range PR body authoring) is correctly implemented in `/implement`, `/monitor-pr`, and `/troubleshoot`'s actual steps, but stale prose in all three still described the old delegate-everything convention — a model reading only those lines would spawn unnecessary agents.

`/implement`'s Purpose bullet, agent cost table, and Important Notes are rewritten; the cost table's "Phase 3,5 | Commits and PR" row was wrong on both counts — Phase 3 commits already run inline, and only Phase 5's large-range PR body authoring still uses `git-operator`. `/monitor-pr`'s Step 2 prose, comment-handling table, and Design Notes bullet now match Step 3.3's actual inline commit+push. `/troubleshoot`'s orchestration table and example session now match Phase 7's actual inline commit.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.16.6...v1.16.7

## [1.16.6] - 2026-07-11

## What's Changed

1 commit: 1 fix. No breaking changes.

### Bug Fixes

- **skills**: reconcile allowed-tools with skills' own mandatory bash — SKILLS-065

Several skills declared `allowed-tools` narrower than the bash their own mandatory blocks execute — most commonly the shared config-sourcing block (`source .../resolve-config.sh`) and the `.active-sessions` jq/flock dance — causing permission prompts on every invocation or hard blocks in headless/CI runs.

`epic` and `load-context` widen to unrestricted `Bash`, matching sibling skills that already work this way (`create-requirements`, `implement`, `troubleshoot`, `resume-work`). Twelve other skills (`pr-review`, `refactor`, `work-status`, `feedback`, `create-proposal`, `report-issue`, `brainstorm`, `add-product-knowledge`, `update-context`, `update-documentation`, `commit`, `release` and its three siblings) get specific missing patterns added instead — `source`, `jq`, `flock`, `mv`, `rm`, `touch`, `pwd`, `cat`, `grep`, `bash`, `false` — preserving their tighter scoping.

Adds an A6 validator check in `scripts/validators/skill-structure.sh` that scans each skill's fenced bash blocks and inline Context `!`command`` snippets for a fixed watchlist of commonly-missed commands, to catch regressions on this class of bug.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.16.5...v1.16.6

## [1.16.5] - 2026-07-11

## What's Changed

1 commit: 1 chore. No breaking changes.

### Chores

- **skills**: remove deprecated `install.sh` references — SKILLS-064

`install.sh` was replaced by marketplace install (`/plugin install nexus@claude-skills`), but ~21 skills still stamped a shared config-sourcing block referencing it: a comment claiming "`./install.sh` users fall back to `~/.claude`" and an error message telling users to "Install via marketplace or run `./install.sh`". Both are reworded — the comment now says "legacy local copies fall back to `~/.claude`", and the error points users to reinstall the plugin (`/plugin install nexus@claude-skills`). `configuration-init`'s "When to Use" bullet, which told users to run `install.sh` to install skills globally, now references the marketplace install command instead.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.16.4...v1.16.5

## [1.16.4] - 2026-07-11

## What's Changed

1 commit: 1 fix. No breaking changes.

### Bug Fixes

- **plugin**: fix four broken inter-skill handoffs — SKILLS-063

`/epic` writes only `spec.md` per ticket (no per-ticket `state.json`) at `$WORK_DIR/{epic-id}/{ticket-id}/`, but `/implement` advertised a flat `/implement {ticket-id}` and hard-failed on the missing state.json. Now instructs `/implement {epic-id}/{ticket-id}`, and `/implement`'s Phase 0.2 waives the state.json check (creating the feature branch fresh) when `spec.md` + parent `EPIC_PLAN.md` are present.

`/brainstorm promote` handed off `--from-brainstorm {slug} {ticket-id}`, but `/create-requirements` Stage 1.1 always re-prompted for the ticket regardless, silently dropping the trailing argument. Stage 1.1 now consumes a ticket-formatted token from `$ARGUMENTS` when present. Also removed brainstorm's blank-ticket fallback to the slug itself, which never matches the required ticket format and was guaranteed to fail validation.

`/review-plan` told users to paste revised plan text into `/implement`, which only accepts a work directory or a requirements file. Now writes the revised plan to `.claude/session-state/` and hands off the file path.

`/todo-work` passed the raw TODO item title as the `/implement` identifier, which never matches an actual `state.json`. Now checks for a matching state.json first; routes to `/create-requirements` instead when absent. Also fixes a worktree path bug (`resolve_worktree_root` already returns an absolute path; concatenating `$REPO_ROOT` onto it produced a mangled path) and gates worktree creation on the `worktree.enabled` opt-in, skipping it for the `/implement` handoff (which manages its own).

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.16.3...v1.16.4

## [1.16.3] - 2026-07-11

## What's Changed

1 commit: 1 fix. No breaking changes.

### Bug Fixes

- **plugin**: fix broken commands and unreachable loop caps — SKILLS-062

`pr-review`'s GitHub review-posting command (6R.4) was empirically broken — `-f` fields alongside `--input` were silently dropped into the query string instead of the request body, so the review summary never posted, and `event="PENDING"` isn't a valid Reviews API value. It now builds one JSON payload and omits `event` to get the intended pending-review behavior.

`monitor-pr`'s iteration cap only advanced when a fix was pushed, so a green-but-unapproved PR polled forever; it now increments every pass and adds an `awaiting_review` terminal state. Its CI poll loop (20 min) exceeded the harness's 10-minute per-call cap; reduced to a ~9-minute round with an explicit re-invoke budget. Its `EXIT` trap for tmpfile cleanup was a no-op across the loop's real lifetime and has been replaced with a persisted JSON state file plus one explicit cleanup step.

`implement`'s resume path could null out the PR target branch after the requirements→implementation state transition moved branch info under `.requirements.branches`; resume now reads that path with a fallback.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.16.2...v1.16.3

## [1.16.2] - 2026-07-11

## What's Changed

1 commit: 1 fix. No breaking changes.

### Bug Fixes

- **plugin**: fix marketplace-portability paths across skills and agents — SKILLS-061

Replaces hardcoded `~/.claude/shared|templates|agents/` prose paths (which only resolve for deprecated `install.sh` installs) with `${CLAUDE_PLUGIN_ROOT}`-first resolution across 13 skills, 5 agents, and `plugin/CLAUDE.md`. Extracts the manifest envelope/upsert contract into `plugin/shared/manifest-schema.md` and repoints 10 dead `docs/manifest-system.md` links at it. Fixes `configuration-init`'s dead-end where a missing template forced marketplace users toward `install.sh` with no other path forward — it now warns and continues.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.16.1...v1.16.2

## [1.16.1] - 2026-07-08

## What's Changed

Updated model IDs across all plugin agents and skills to use the latest Claude models (Sonnet 5, Opus 4.8).

### Chores

- **models**: Upgrade Sonnet 4.6 → Sonnet 5 and Opus 4.7 → Opus 4.8 across 20 agents and 31 skills

**Full Changelog**: https://github.com/nexus-a1/claude-skills/compare/v1.16.0...v1.16.1

## [1.16.0] - 2026-05-28

## What's Changed

4 commits: 1 feature addition, 1 fix, 2 docs updates. Ships SKILLS-059 (hook runtime profiles and kill-switch) on top of v1.15.0.

### Features

- **hooks**: Add `NEXUS_HOOK_PROFILE` (full/minimal/off) and `NEXUS_DISABLED_HOOKS` kill-switch to all 7 hooks. Safety hooks (git-mutation-guard, validate-commit) warn loudly when bypassed via env vars or profile setting (SKILLS-059). Bash hooks now strip whitespace from hook names in disabled list, matching Python behavior.

### Bug Fixes

- **hooks**: Strip whitespace from `NEXUS_DISABLED_HOOKS` in bash case match — `NEXUS_DISABLED_HOOKS="notify, audit"` now correctly disables audit in all 5 bash hooks

### Documentation

- **shared**: New `plugin/shared/hook-profiles.md` — full reference with hook catalogue, common scenarios, and safety notes
- **CLAUDE.md**: Added Hook Management section with quick-ref table for env vars

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.15.0...v1.16.0

## [1.15.0] - 2026-05-28

## What's Changed

12 commits: 6 feature additions, 4 fixes, 3 docs updates, 1 test. Ships three ECC P2 quick wins and follows up on the meta-security audit (SKILLS-056 from v1.14.0).

### Features

- **rules**: Add strategic-compaction guidance to workflow.md (SKILLS-057) — clarifies when to compact context, what survives, and practical implications
- **security**: Add plugin self-security audit mode to security-auditor + deep config checks 27-31 to healthcheck (SKILLS-056)
- **validators**: Add E-series config-security CI validator for remote-pipe-to-shell, unpinned versions, eval-on-external-input checks (SKILLS-056)
- **validators**: Add C5c config-audit reference integrity check (SKILLS-056)
- **healthcheck**: Enable config-security checks 27-31 in deep mode (SKILLS-056)

### Bug Fixes

- **review**: Address three automated review findings (SKILLS-058)
- **validators**: Handle compact and entry-on-bracket-line JSON in no-jq awk fallback (SKILLS-056)
- **validators**: Handle eval-in-comment + no-jq mcpServers edge cases (SKILLS-056)
- **validators**: Harden config-security no-jq fallback + add regression tests (SKILLS-056)

### Governance & Documentation

- **governance**: Add CONTRIBUTING.md with Skill Adaptation Policy, direct-port review habit, and Supply-Chain Guard checklist (SKILLS-058)
- **pr-review**: Add Supply-Chain Review section for human judgment calls validator cannot catch (SKILLS-058)
- **agents**: Document security-auditor config-audit mode (SKILLS-056)

### Testing

- **validators**: Make config-security regression tests sound (SKILLS-056)

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.14.0...v1.15.0

## [1.14.0] - 2026-05-27

## What's Changed

This release completes all Phase 1 items from the ECC (Evaluating Claude Code) assessment. 10 commits: 5 new features, 3 fixes, 1 docs, 1 test. No breaking changes.

### Features

- **security**: agent-config & plugin self-security audit (meta-security) — SKILLS-056
- **healthcheck**: add config-security checks 27–31 to deep mode — SKILLS-056
- **validators**: add E-series config-security CI validator — SKILLS-056
- **validators**: add C5c config-audit reference integrity check — SKILLS-056
- **security**: add config-audit mode to security-auditor — SKILLS-056

### Bug Fixes

- **validators**: address automated review findings (E2 eval-in-comment + E4 no-jq mcpServers) — SKILLS-056
- **validators**: handle compact and entry-on-bracket-line JSON in no-jq awk fallback — SKILLS-056
- **validators**: harden config-security no-jq fallback + add tests — SKILLS-056

### Other Changes

- **docs**: document security-auditor config-audit mode — SKILLS-056
- **test**: make config-security regression tests sound — SKILLS-056

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.13.0...v1.14.0

## [1.13.0] - 2026-05-26

# Release v1.13.0

## What's Changed

20 commits: 11 features, 7 fixes, 1 docs. Complete implementation of ECC assessment P0–P4 (security baselines for prompt injection, stale-context replay, subagent retrieval discipline, acceptance-criteria-as-graders framework, and cross-reference validation). No breaking changes.

### Features

**Security & Defense** (SKILLS-052):
- **shared**: Prompt-injection defense baseline for ingestion agents (9 agents protected) — [`plugin/shared/prompt-defense.md`](https://github.com/nexus-a1/claude/blob/master/plugin/shared/prompt-defense.md)
- **agents**: Wire prompt-injection defense into context-builder, archaeologist, business-analyst, code-reviewer, security-auditor, product-expert, aws-architect, archivist, database-analyst, integration-analyst agents
- **validators**: Add C5 shared-reference-integrity checks for cross-file references

**Protocol & Discipline** (SKILLS-053 & SKILLS-054):
- **shared**: Stale-context replay guard (historical reference framing + 6 rules) — [`plugin/shared/replay-guard.md`](https://github.com/nexus-a1/claude/blob/master/plugin/shared/replay-guard.md)
- **shared**: Subagent-context discipline (iterative retrieval with 3-cycle hard cap) — [`plugin/shared/subagent-context-discipline.md`](https://github.com/nexus-a1/claude/blob/master/plugin/shared/subagent-context-discipline.md)
- **skills**: Wire dispatch-site anchors for stale-context guard (`/load-context`, `/resume-work`) and subagent discipline (`/create-requirements`, `/troubleshoot`, `/refactor`)

**Quality & Evaluation** (SKILLS-055):
- **shared**: Eval concepts grader taxonomy (code/rule/model/human evidence types + reliability vocabulary) — [`plugin/shared/eval-concepts.md`](https://github.com/nexus-a1/claude/blob/master/plugin/shared/eval-concepts.md)
- **agents**: Grader-tag ACs in business-analyst (marks evidence type for each AC); cite AC IDs in quality-guard gates
- **skills**: Per-AC PASS/FAIL eval reporting in `/implement` (Phase 4.5) and `/troubleshoot --spec` (Phase 6.3); grader-tag slot in AC template (`/create-requirements`)

### Bug Fixes

- **troubleshoot**: Harden `--spec` parser (quote-aware, handles paths with spaces) — QA gate GATE 2 fix
- **docs**: Add `replay-guard.md` to plugin/shared tree in CLAUDE.md reference
- **docs**: Add docs/workflows/release/ to CLAUDE.md tree
- **docs**: Add docs/assets/ to CLAUDE.md tree
- **pr-review**: Address three post-PR review findings (prompt-defense snippet self-sufficiency)
- **review**: Make prompt-defense snippet self-sufficient for AC-SEC-2/6
- **docs**: Resolve healthcheck WARNs (missing assets/ and workflows/release/ tree nodes)

### Documentation & Reference Updates

- **docs**: Note grader-tagging and per-AC eval reporting in agents.md and skills.md references

## Deployment Notes

### New Files (Installation Required)

All new shared files are installed to `~/.claude/shared/` by the marketplace:
- `plugin/shared/prompt-defense.md` — 7 defense rules; required for all ingestion agents
- `plugin/shared/replay-guard.md` — 6 replay-guard rules; required for `/load-context` and `/resume-work`
- `plugin/shared/subagent-context-discipline.md` — iterative retrieval protocol; required for `create-requirements`, `implement`, `troubleshoot`, `refactor`
- `plugin/shared/eval-concepts.md` — grader taxonomy and reliability vocabulary; referenced by `quality-guard` agent and per-AC eval reports

### Modified Agents & Skills

- **Agents**: business-analyst (grader-tag instruction), quality-guard (AC-ID citation)
- **Skills**: `/create-requirements` (AC template), `/implement` (per-AC eval reporting), `/troubleshoot` (`--spec` opt-in per-AC section)

### Validation

All 261 validators (A/B/C series) pass. Cross-reference integrity (C5) enforced for new shared files.

---

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.12.0...v1.13.0

## [1.12.0] - 2026-05-25

## What's Changed

5 commits: 2 features, 2 fixes, 1 chore. No breaking changes.

### Features

- **update-context**: make /update-context session-aware
- **update-context**: session-aware /update-context + repo-wide session-id fix

### Bug Fixes

- **session**: key .active-sessions map by the session id the runtime actually injects
- **update-context**: address PR review comments

### Other Changes

- [SKILLS-051] chore(cleanup): deprecate install.sh references in CLAUDE.md and update-context

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.11.0...v1.12.0

## [1.11.0] - 2026-05-24

## What's Changed

1 commit: 1 feat. No breaking changes.

### Features

- **release**: Fetch remote tags before version recommendation — ensures version suggestions are based on the authoritative tag set, not stale local tags. Includes markers to warn users when fetches fail or when offline. See PR #225 for details.

**Full Changelog**: https://github.com/anthropics/claude-code/compare/v1.10.0...v1.11.0

## [1.10.0] - 2026-05-24

## What's Changed

6 commits: 2 features, 2 bug fixes, 2 maintenance commits. No breaking changes.

### Features

- **quality-guard**: Independent-first review mode where the contrarian reviewer traces code paths first, then reconciles agent findings. Terminal review pass lifts output-ceiling to report all severity levels (BLOCKING/IMPORTANT/ADVISORY). Prevents suppressed medium/low findings that slip through intermediate passes.
- **implement + pr-review**: Architect agent is now conditionally gated into post-implementation code review when structural changes are detected (module/boundary changes, shared/core services, new DI patterns, public interface changes, etc.). Validates built code against the Phase 2 plan and flags design-drift before PR.

### Bug Fixes

- Replace stale "ALL THREE agents" references with "the QA agents" (agent-count-agnostic as architect joins optionally)
- Fix stale "four QA files" prose that didn't account for architect's conditional output file

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.9.0...v1.10.0

## [1.9.0] - 2026-05-24

## What's Changed

1 commit since v1.8.11: 1 feat. No breaking changes.

### Features

- **todo-work**: hand off directly via Skill tool instead of printing a slash-command string, enabling seamless invocation of `/review-plan` or `/implement` from within the todo-work flow — SKILLS-000

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.8.11...v1.9.0

## [1.8.11] - 2026-05-24

## v1.8.11

**1 fix**: resolve origin-first branch resolution to defeat stale local refs in release workflows.

### Bug Fixes

- **release**: Resolve `origin/<ref>` first to prevent stale local refs from masking upstream state. Fixes false "No commits to release" errors when a local release branch is behind the remote. ([#49](https://github.com/nexus-a1/claude-skills/issues/49))

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.8.10...v1.8.11

## [1.8.10] - 2026-05-06

## What's Changed

1 commit since v1.8.9: 1 docs. No breaking changes.

### Other Changes

- **assessments**: evaluate Garry Tan plan-mode patterns (#220)

**Full Changelog**: https://github.com/nexus-a1/claude-skills/compare/v1.8.9...v1.8.10

## [1.8.9] - 2026-05-01

## What's Changed

### Performance
- drop Step 1 re-runs of resolve-latest-release (#218) - Reduces token spend in release skill workflow by skipping redundant resolve-latest-release invocations

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.8.8...v1.8.9

## [1.8.8] - 2026-05-01

## What's Changed

### Performance
- Strip rendered command strings from plan JSON (#217)

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.8.7...v1.8.8

## [1.8.7] - 2026-05-01

## What's Changed

1 commit: 1 perf. No breaking changes.

### Performance

- **release**: cap commits-data output and drop full sha — reduces token waste in release notes generation by eliminating redundant full commit SHAs.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.8.6...v1.8.7

## [1.8.6] - 2026-05-01

## What's Changed

### Performance
- Trim pr-merge --plan output for token cost (#215)

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.8.5...v1.8.6

## [1.8.5] - 2026-05-01

## What's Changed

1 commit: 1 performance improvement

### Performance
* f06bf26 [SKILLS-000] perf(monitor-pr): trim runtime token cost so skill stays under 200k

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.8.4...v1.8.5

## [1.8.4] - 2026-05-01

## What's Changed

### Bug Fixes
- **fix(skills)**: Fetch origin target before PR description generation ([8e1ee30](https://github.com/nexus-a1/claude/commit/8e1ee30a6c29687ae2f5c4c9ea96b68a059ce76c))

Ensures commit ranges for PR bodies reflect current upstream state, not stale local refs. Fixes `/create-release`, `/implement`, and `pr-create.sh` to fetch the target branch before computing commit deltas.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.8.3...v1.8.4

## [1.8.3] - 2026-04-29

## What's Changed

### Bug Fixes
- [SKILLS-000] fix(release): single-JSON apply + clean MERGED blocking_issues

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.8.2...v1.8.3

## [1.8.2] - 2026-04-29

## What's Changed

### Bug Fixes
- Restore single-digit ticket support + fix test assertions
- Split compound context cmd + strengthen base-branch test
- Fetch remote tags at skill load + fix cached tag check
- Tighten ticket regex + add --base-branch to version-suggest

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.8.1...v1.8.2

## [1.8.1] - 2026-04-29

## What's Changed

This patch release includes shell library refactoring, quality improvements, and bug fixes across the release management skills.

### Release Engineering
- **Shell Library Migration** — All three release skills (`/create-release-branch`, `/create-release`, `/merge-release`, `/release`) converted to shell-backed dispatchers. This consolidates release logic into reusable, testable shell scripts.
- **Bug Fixes** — Corrected version suggestion base-branch handling, fixed duplicate "release/" prefix in error messages, hardened permission validation for security.

### Testing & Quality
- **Integration Tests** — Fixed invalid jq syntax in pr-merge test assertions.
- **CI Linting** — Resolved shellcheck warnings (SC2034, SC2317, SC1091) across scripts.
- **Ticket Extraction** — Made commit ticket pattern matching case-insensitive.

### Documentation
- **Release Workflow Guide** — Added comprehensive `docs/workflows/release/README.md` with step-by-step process and architecture diagram.
- **Scripts Reference** — Updated documentation to list all shell scripts and their roles.

### Security
- **Input Validation** — Tightened permission glob in release scripts to require `--` prefix for safety.
- **PII/Sensitive Data** — Hardened `report-issue` skill to prevent accidental sensitive data exfiltration.

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.8.0...v1.8.1

## [1.7.1] - 2026-04-25

## What's Changed

### Security
- **report-issue skill hardening** — Added deterministic bash grep gate that hard-blocks `gh issue create` on high-confidence secret prefixes (AWS/GitHub/Slack/Stripe/Anthropic/OpenAI/Google). Strengthened LLM sensitivity check with explicit pattern catalog and fixed bypass paths (Additional Notes, issue title). Pre-marketplace validation.

### Features
- **create-requirements & epic: Spec-Driven Development** — Requirements now include structured success criteria, acceptance tests, and implementation spec inline. Epic decomposition auto-validates against spec.

### Bug Fixes
- Prevent pr-review crash in non-git CWD
- Surface CWD in create-release-branch preflight

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.7.0...v1.7.1

## [1.8.0] - 2026-04-25

## What's Changed

### Features
- Adopt Spec-Driven Development for /create-requirements and /epic (#205) — Restructured requirements output into canonical spec.md, plan.md, and tasks.md for clearer audience separation (product/technical/execution), improved downstream consumption, and better artifact traceability in the knowledge base.

### Bug Fixes
- Surface CWD in create-release-branch preflight (#204) — Improved error messaging to show working directory context when validation fails.

**Full Changelog**: https://github.com/nexus-a1/claude-skills/compare/v1.7.0...v1.8.0

## [1.7.0] - 2026-04-24

## What's Changed

### Features
- `/todo-work`: create isolated worktree before handoff (#202)
- `/release`: add `--fasttrack` flag (#203)

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.6.3...v1.7.0

## [1.6.4] - 2026-04-24

## What's Changed

### Features
- Add `--fasttrack` flag to `/release` skill for non-interactive releases by @nexus-a1 in #203

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.6.3...v1.6.4

## [1.6.3] - 2026-04-24

## Bug Fixes

- Prevent pr-review crash in non-git CWD (#201)
- Ground next-version suggestion in current repo (#200)

**Full Changelog**: https://github.com/nexus-a1/claude-skills/compare/v1.6.2...v1.6.3

## [1.6.2] - 2026-04-24

## What's Changed

### Bug Fixes
- [SKILLS-000] fix(release): enforce version-only GitHub release title

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.6.1...v1.6.2

## [1.6.1] - 2026-04-24

## What's Changed

### Features
- Enforce {TICKET}-{slug} work directory naming convention across skill ecosystem
- Add /add-product-knowledge skill for enriching product context
- Integrate playwright-engineer into /implement Phase 4 QA
- Add migrate mode for legacy configuration formats in /configuration-init

### Refactoring
- Extract conditional sections to references for better maintainability
- Refactor /implement worktree setup and auto-fix loop
- Code structure improvements across skills

### Documentation
- Add skill composition guidance to principles
- Document work directory naming convention in CLAUDE.md
- Clarify /implement consumes identifiers from /create-requirements
- Defer knowledge-sync workflow (ADR 008)

### Fixes
- Correct circular variable definitions in epic skill
- Address code review findings and template inconsistencies
- Align product-knowledge category with documentation
- Add missing allowed tools (xargs/basename/sort)

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.6.0...v1.6.1

## [1.6.0] - 2026-04-23

## What's Changed

### Features
• [SKILLS-000] feat(skills): add /add-product-knowledge skill
• [SKILLS-000] feat(configuration-init): add migrate mode for legacy formats (#193)
• [SKILLS-000] feat(skills): integrate playwright-engineer into /implement Phase 4 QA (#3)

### Bug Fixes & Improvements
• [SKILLS-000] fix(docs): align add-product-knowledge category with docs/skills.md
• [SKILLS-000] fix(skills): add missing xargs/basename/sort to allowed-tools
• [SKILLS-000] refactor(skills): use resolve_artifact_typed in add-product-knowledge
• [SKILLS-000] fix(skills): address code review findings for add-product-knowledge
• [SKILLS-000] refactor(skills): extract conditional sections to references/ for create-requirements and create-proposal
• [SKILLS-000] refactor(implement): extract worktree setup and auto-fix loop to references (#2)

### Documentation
• [SKILLS-000] chore(docs): archive deep-dive assessment and record won't-do decisions
• [SKILLS-000] docs(principles): add skill composition guidance (#10)
• [SKILLS-000] docs(decisions): defer knowledge-sync workflow via ADR 008 (#5)

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.5.4...v1.6.0

## [1.5.4] - 2026-04-23

## What's Changed

### Documentation
- docs(assessment): mark item #9 done — output caps already landed
- docs(assessment): correct hook count 8→9 per review
- docs(skills): cross-link /work-status and /update-context scopes (#187)

### Testing
- test(hooks): add coverage for credential-scan and git-mutation-guard (#188)

### Other Changes
- Deep-dive assessment + merge /local-pr-review into /pr-review --local (#186)

**Full Changelog**: https://github.com/anthropics/claude-skills/compare/v1.5.3...v1.5.4

## [1.5.3] - 2026-04-23

## What's Changed

### Features
- Rename `/status` to `/work-status` and add lifecycle tracking — sessions now support explicit `ready_to_implement` → `in_progress` → `qa_ready` → `qa` → `done` states with optional `--update` and `--sync` modes (#184)

### Bug Fixes
- Ship logo inside plugin so marketplace README renders correctly (#185)

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.5.2...v1.5.3

## [1.5.2] - 2026-04-22

## What's Changed

### Features
- feat(release): centralize release terminology and latest-release resolution (#183)

### Bug Fixes
- fix(skills): feedback resolves identifier from disk only, confirms with user (#182)
- fix(skills): cap todo-work pick list at 3 items + Cancel (#180)

### Documentation
- docs(skills): clarify load-requirements scope, point at load-context for in-flight tickets (#181)

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.5.1...v1.5.2

## [1.5.1] - 2026-04-22

## What's Changed

### Bug Fixes
* dcb7a28 [EXT-15709] fix(plugin): apply process improvements from EXT-15709 feedback (#179)

### Maintenance
* a4de5e2 [SKILLS-000] chore(license): set copyright holder to Michal Traczewski
* d41a4bc [SKILLS-000] chore(repo): update references after migration to nexus-a1

**Full Changelog**: https://github.com/nexus-a1/claude/compare/v1.5.0...v1.5.1

## [1.5.0] - 2026-04-18

## What's Changed

### Features
- 2f0062d [SKILLS-006] feat(skills): complete auto-context sentinel plumbing (PR 2) (#176)
- 35529f2 [SKILLS-006] feat(hooks): auto-update ticket context via opt-in PostToolUse hook (#175)
- 33a4b2b [SKILLS-000] feat(skills): list all pending TODO items inline in /todo-work
- ceda362 [SKILLS-000] feat(plugin): pin explicit model versions across skills and agents (#172)

### Improvements
- 72a1446 [SKILLS-000] refactor(git): hook-first git mutations, narrow git-operator

### Bug Fixes
- c7e89a8 [SKILLS-000] fix(ci): address code reviewer suggestions in TODO.md
- de792ee [SKILLS-000] fix(hooks): replace python3 with grep, drop misleading allowlist entry
- 15528ee [SKILLS-000] fix(commit): correct credential-scan bypass instruction
- 4f5858c [SKILLS-000] fix(hooks): address review findings from PR #173

### Other Changes

**Full Changelog**: https://github.com/traczewskim/claude/compare/v1.4.4...v1.5.0

## [1.4.4] - 2026-04-17

## What's Changed

### Features
- Work-issue worktree isolation + /create-requirements hand-off (#170)

### Bug Fixes
- Stop /todo Step 6 from failing when user adds details (#169)

### Other Changes
- Replace todo-work clipboard step with inline hand-off proposal (#171)

**Full Changelog**: https://github.com/traczewskim/claude-skills/compare/v1.4.3...v1.4.4

## [1.4.3] - 2026-04-16

## What's Changed

### Features
- Add A5/context-bash-safety validator check to skill-structure — catches compound operators and bare git commands in !`...` Context patterns before they reach users

### Bug Fixes
- Harden Context bash in 4 remaining skills against non-git CWD and compound operators (local-pr-review, release, commit, create-release-branch)
- Complete hardening of merge-release skill with pre-flight check

## Scope

This release completes the proactive hardening sweep following issues #32, #34, #38, #39, #41, and #42. Added A5 validator prevents recurrence.

**Full Changelog**: https://github.com/traczewskim/claude/compare/v1.4.2...v1.4.3

## [1.4.2] - 2026-04-16

## What's Changed

### Bug Fixes
- **fix(skills):** Add exit-0 fallbacks to create-release Context commands (#165) — Completes SKILLS-039 by adding `|| echo "..."` fallbacks to all Context bash commands in `/create-release`, ensuring the skill loads even when git commands exit non-zero in certain environments (e.g., monorepo subdirectories).

**Full Changelog**: https://github.com/traczewskim/claude/compare/v1.4.1...v1.4.2

## [1.4.1] - 2026-04-16

## Bug Fixes

- **[SKILLS-038]** fix(skills): handle non-git CWD in create-release-branch — frontmatter git commands now gracefully fall back when invoked from a non-git directory (e.g., monorepo root), with a pre-flight check guiding users to cd into the service repo
- **[SKILLS-039]** fix(skills): handle non-git CWD in create-release — same fix applied to /create-release skill for consistency with sibling release workflow skills

## What's Changed

Both skills now detect when the current working directory is not a git repository and provide actionable error messages instead of crashing with `fatal: not a git repository`. This enables running skills in monorepo environments where the user may be in a non-git parent directory.

**Full Changelog**: https://github.com/traczewskim/claude/compare/v1.4.0...v1.4.1

## [1.4.0] - 2026-04-15

## What's Changed

### Features
- **New skill `/review-plan`** — pre-implementation design review via architect + quality-guard (and optionally security-auditor with `--security` or keyword heuristic). Produces findings report + revised plan for paste into `/implement`. ([#161](https://github.com/traczewskim/claude/pull/161))
- **New skill `/todo-work`** — companion to `/todo`: lists pending items from `TODO.md`, lets you pick one, flips it to `In progress`, and prints a ready-to-paste `/review-plan` or `/implement` invocation (clipboard copy when available). ([#162](https://github.com/traczewskim/claude/pull/162))

### Bug Fixes
- **`/monitor-pr` Step 2** — inlined local checkout alignment to avoid unnecessary subagent spin-up (~17k tokens saved per invocation) while preserving `--ff-only` safety. ([#160](https://github.com/traczewskim/claude/pull/160))

### Plugin surface
- Skill count: 30 → 31 active (project-local stays at 3)
- Agent count unchanged (20)

**Full Changelog**: https://github.com/traczewskim/claude/compare/v1.3.0...v1.4.0

## [1.3.0] - 2026-04-15

## What's Changed

### Features
- **Output Discipline**: Enforce output size caps across 12 agents with dual-save state files containing distilled summaries
- **Phase-Boundary Summarization**: Implement automatic summarization in /implement and /create-requirements pipelines
- **Credential Scanning**: Add content scan for credentials before staging changes
- **--light Mode**: Add --light mode to create-proposal for reduced token usage
- **Plugin Distribution**: Source resolve-config.sh from ${CLAUDE_PLUGIN_ROOT} for marketplace compatibility
- **Visual Branding**: Add claude-skills logo to README header

### Bug Fixes
- Fix compound shell patterns in release skill and create-release-branch
- Sharpen git-operator task discipline to prevent off-task drift
- Remove unsupported push trigger from healthcheck workflow
- Fix README logo visibility and relative paths
- Expand git-operator allow list with explicit per-command entries

### Other Changes
- Add .claude/worktrees artifacts to gitignore
- Add direction log for tracking ongoing initiatives
- Improve README styling and professional presentation

**Full Changelog**: https://github.com/traczewskim/claude-skills/compare/v1.2.0...v1.3.0

## [1.2.0] - 2026-04-10

## What's New

### Features
- **`/monitor-pr`** — New skill to shepherd open PRs: polls CI, surfaces review comments, and posts status updates automatically (SKILLS-022)
- **`/load-context` handoff** — `/resume-work` and `/implement` now hand off to `/load-context` for richer context loading on session resume (SKILLS-022)

### Fixes
- **git-operator enforcement** — `git-mutation-guard.sh` hook now blocks all mutations unless run via `git-operator` agent with `GIT_AUTHORIZED=1`. Covers `rm`, `mv`, `restore`, `clean`, long-form tag flags, and anchors bypass regex to start of command (SKILLS-024)
- **monitor-pr hardening** — Handles stale comments, exit-8 edge cases, and orphan polls (SKILLS-025)
- **Hook regex anchoring** — Mutation regexes now anchored to prevent false positives on `grep`/`cat` commands containing git substrings (SKILLS-027)
- **Test exit codes** — `run-tests.sh` now correctly propagates non-zero exit codes in non-verbose mode (SKILLS-026)
- **git-operator token efficiency** — Quiet flags added throughout to reduce verbose output (SKILLS-023)

### Documentation
- git-operator: `GIT_AUTHORIZED=1` list now includes `git rm`, `mv`, `restore`, `clean` (SKILLS-028)
- `plugin/CLAUDE.md` delegation table updated with all mutation commands
- `docs/agents.md`, `docs/installation.md`, `plugin/hooks/git-mutation-guard.sh` header comments synced (SKILLS-029)
- `plugin/skills/brainstorm/README.md`: documented `--light` flag and `promote` subcommand

### CI
- Healthcheck workflow now triggers on `push: branches: [master]` — badge in README stays green after merges (SKILLS-029)
- Added git-operator agent tests: output minimization and `GIT_AUTHORIZED=1` co-convention (SKILLS-024)

## [1.1.6] - 2026-04-08

## What's Changed

### Features
- Add /work-feedback project-local skill and feedback reports (#129)

### Bug Fixes
- Rename debug skill to troubleshoot to avoid native command conflict (#128)
- Rename context skill to load-context to avoid native command conflict (#125)
- Rewrite `gh pr view` to use --json to dodge projectCards GraphQL deprecation (#122)
- Quote argument-hint values to prevent YAML list parsing (#124)

### Documentation
- Clarify worktree isolation is opt-in (default off) (#123)
- Clarify git-operator delegation boundaries with explicit allow/delegate table (#121)

**Full Changelog**: https://github.com/anthropics/claude-skills/compare/v1.1.5...v1.1.6

## [1.1.5] - 2026-04-04

## What's Changed

### Bug Fixes
- [SKILLS-014] fix(skills): delegate git mutations to git-operator in create-requirements, local-pr-review, rebuild-requirements-index (#120)

**Full Changelog**: https://github.com/traczewskim/claude/compare/v1.1.4...v1.1.5

## [1.1.4] - 2026-04-04

## What's Changed

### Features
- Add /work-issue project-local skill (#116)
- Make /work-issue autonomous with full PR cycle (#117)

### Bug Fixes
- Add Bash(yq:*) to update-context allowed-tools (#118)
- Prevent git commit in /context Phase 3 for multi-repo workspaces (#119)

**Full Changelog**: https://github.com/traczewskim/claude/compare/v1.1.3...v1.1.4

## [1.1.2] - 2026-04-02

## Bug Fix

- **fix(implement):** Delegate all git mutation operations to git-operator agent (#114, fixes nexus-a1/claude-skills#8)
  - Phase 0.2: `git checkout` → git-operator delegation
  - Phase 5.1: `git push` → git-operator delegation
  - Phase 5.3: `gh pr create` → git-operator delegation
  - Clarified delegation rule in Important Notes (read-only checks and worktree ops remain inline)

## [1.1.1] - 2026-04-02

## Bug Fix

### Fix YAML frontmatter rendering on GitHub

Quoted `allowed-tools` values containing colons (e.g., `Bash(jq:*)`) in 17 skill frontmatter blocks. GitHub's YAML parser rejected unquoted colons as invalid mapping syntax, causing `Error in user YAML` when viewing SKILL.md files on GitHub.

No behavioral change — Claude Code receives the identical parsed value with or without quotes.

### Full Changelog
https://github.com/traczewskim/claude/compare/v1.1.0...v1.1.1

## [1.1.0] - 2026-04-02

## What's New

### Project-agnostic git worktree isolation

Code-modifying skills (`/implement`, `/debug`, `/refactor`) can now operate in isolated git worktrees, keeping your working tree clean and enabling parallel work on multiple tickets.

**Zero-config auto-detection:**
- Inside a git repo → single-repo mode (uses `EnterWorktree`/`ExitWorktree`)
- Plain directory with git repos as subdirs → multi-repo mode (per-service worktrees via `git worktree add`)

**Opt-in via configuration:**
```yaml
# .claude/configuration.yml
worktree:
  enabled: true
```

**Multi-repo workspace support:**
```
main_dir/
├── .worktrees/TICKET-123/    ← isolated workspace per ticket
│   ├── service1/             ← git worktree
│   └── service2/             ← git worktree
├── service1/                 ← original (untouched)
└── service2/
```

### Changes

- **`resolve-config.sh`**: Added `WORKSPACE_ROOT` anchoring, `WORKSPACE_MODE` auto-detection, worktree helpers, service helpers. All artifact paths now resolve correctly from inside worktrees.
- **`/implement`**: Worktree entry in Phase 0, exit after PR creation, state.json tracking, multi-repo cleanup hint
- **`/debug`**: Worktree entry in Phase 0, auto-removed after commit
- **`/refactor`**: Worktree entry before applying fixes
- **`/resume-work`**: Re-enters worktrees from state.json metadata
- **21 skills**: Synced `BEGIN_SHARED` inline blocks with workspace-aware `resolve-config`
- **Configuration template**: Added `worktree` and `workspace` sections
- **Documentation**: Full reference in `docs/configuration.md`

### Full Changelog
https://github.com/traczewskim/claude/compare/v1.0.7...v1.1.0

## [1.0.7] - 2026-03-31

## Bug Fixes

- Harden release skill `git fetch` shell interpolation with `|| true` guard — prevents skill from aborting at load time when fetch fails (network unavailable, no remote configured, etc.)

**Closes:** nexus-a1/claude-skills#4, nexus-a1/claude-skills#5

**Full Changelog**: https://github.com/traczewskim/claude/compare/v1.0.6...v1.0.7

## [1.0.6] - 2026-03-31

## What's Changed

### Bug Fixes
- [SKILLS-000] fix(skills): surface non-label errors in report-issue stderr handling

**Full Changelog**: https://github.com/traczewskim/claude/compare/v1.0.5...v1.0.6

## [1.0.5] - 2026-03-31

## What's Changed

### Bug Fixes
- [SKILLS-000] fix(skills): handle git fetch failure in release skill context
- [SKILLS-000] fix(hooks): prevent CRLF line endings in distributed scripts
- [SKILLS-000] fix(ci): remove legacy plugin publish job

**Full Changelog**: https://github.com/traczewskim/claude/compare/v1.0.4...v1.0.5

## [1.0.4] - 2026-03-31

## What's Changed

### Features
- feat(skills): add `/nexus:report-issue` skill — draft and submit bug reports or feature requests to the nexus repo using current conversation context, with sensitivity check and confirmation step

### Bug Fixes
- fix(plugin): prevent namespace prefix on agent invocations — stops Claude from incorrectly prepending `nexus:` to agent names (e.g. `nexus:git-operator`), causing "unknown skill" errors
- fix(plugin): remove hardcoded hook paths from `settings.json` — fixes "notify.sh not found" errors on Stop events for marketplace plugin installs

### Other Changes
- chore(plugin): migrate all references from traczewskim to nexus-a1

**Full Changelog**: https://github.com/traczewskim/claude/compare/v1.0.3...v1.0.4

## [1.0.3] - 2026-03-30

## What's Changed

### Bug Fixes
- fix(plugin): prevent namespace prefix on agent invocations — Claude was prepending `nexus:` to agent names (e.g., `nexus:git-operator`) in plugin context, causing "unknown skill" errors. Added explicit CLAUDE.md instruction to always use plain agent names.

**Full Changelog**: https://github.com/traczewskim/claude/compare/v1.0.2...v1.0.3

## [1.0.2] - 2026-03-30

## What's Changed

### Bug Fixes
- fix(plugin): remove hardcoded hook paths from settings.json — fixes "notify.sh not found" error on Stop events for marketplace plugin installs

### Other Changes
- chore(plugin): migrate all references from traczewskim to nexus-a1
- move git status/diff into git-operator, simplify commit skill

**Full Changelog**: https://github.com/traczewskim/claude/compare/v0.1.0-rc.7...v1.0.2

## [1.0.1] - 2026-03-30

## What's Changed

### Fixes
- Migrate all plugin references from `traczewskim/claude-skills` to `nexus-a1/claude-skills` as canonical distribution repo
- Update README install instructions, marketplace.json, plugin.json, and docs/installation.md

**Full Changelog**: https://github.com/traczewskim/claude/compare/v1.0.0...v1.0.1

## [1.0.0] - 2026-03-30

## What's Changed

### Features
- Add nexus-a1/claude-skills publish job to CI
- Rename plugin namespace from `skills` to `nexus`
- Rename `/performance-feedback` to `/feedback`, add GitHub issue creation
- Add team mode support to all multi-agent skills (SendMessage cross-pollination)
- Add `quality-skeptic` agent and enhance agent collaboration
- Add validation, shared principles, `--light` mode, write safety, and cost tracking
- Add bash token-filter hook for reducing bash output tokens
- Add workflow section to doc-writer agent
- Change default execution mode from `subagent` to `team`
- Add `/performance-feedback` retrospective analysis skill
- Add output guidelines to git-operator, aws-architect, refactorer

### Bug Fixes & Improvements
- Move git status/diff into git-operator; simplify commit skill
- Fix skill count drift, shared/ tree duplicate, and C21 validator gap
- Fix plugin skills not recognized after marketplace install (marketplace.json source)
- Fix hooks: remove cargo test override, fix curl combined-flags detection
- Fix bash token-filter hook review findings
- Fix agents: use correct skill reference in archivist scope boundary
- Fix context: replace ls with Glob in artifact scan fallbacks
- Remove invalid fields from plugin.json; use GitHub source in marketplace.json

### Refactoring & Chores
- Assess all 20 agents and fix portability/quality issues (#103)
- 3-round quality audit of all 27 skills; sync README counts
- Rename add-todo skill to `todo`; rename /resume to /resume-work
- Remove stale skill excludes and fix C3 validator false positives
- Apply feedback-driven improvements (F1-F13) across agents, skills, and rules
- Frame repo as plugin factory with marketplace design constraints

**Full Changelog**: https://github.com/traczewskim/claude-skills/compare/v0.1.0-rc.7...v1.0.0
