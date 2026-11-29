# Implementation State File Schema

`$WORK_DIR/{identifier}/state.json`:

```json
{
  "schema_version": 1,
  "type": "implementation",
  "identifier": "JIRA-123",
  "status": "in_progress",
  "started_at": "2024-01-15T10:00:00Z",
  "completed_at": null,

  "requirements": {
    "branches": {
      "base": "master",
      "feature": "feature/JIRA-123",
      "remote_pushed": false
    }
  },

  "phases": {
    "plan": {"status": "completed"},
    "implement": {"status": "in_progress", "chunks_completed": 2, "chunks_total": 3},
    "qa": {"status": "pending", "note": "tests + review + security run in parallel"},
    "qa_gate": {
      "status": "pending",
      "findings": {
        "critical": {"total": 0, "resolved": 0, "unresolved": 0},
        "important": {"total": 0},
        "minor": {"total": 0}
      },
      "auto_fixes_applied": 0,
      "auto_fixes_failed": 0,
      "gate_result": null,
      "report_path": null
    },
    "pr": {"status": "pending"},
    "archived": {
      "status": "pending | completed | unavailable | failed",
      "trigger": null,
      "published": false,
      "declined_at": []
    }
  },

  "plan": {
    "chunks": [
      {"id": 1, "description": "Create service", "files": ["..."], "status": "completed", "commit": "abc123"},
      {"id": 2, "description": "Add endpoint", "files": ["..."], "status": "completed", "commit": "def456"},
      {"id": 3, "description": "Add UI", "files": ["..."], "status": "pending"}
    ]
  },

  "ticket": "JIRA-123",
  "ticket_asked": true,

  "implemented_files": ["src/Service/...", "src/Controller/..."],
  "commits": ["abc123", "def456"],
  "pr": null,

  "updates": [
    {"timestamp": "2024-01-15T14:22:00Z", "note": "Discovered webhook requirement — adds scope to chunk 3"}
  ]
}
```

`requirements.branches` is preserved from the requirements-phase state.json
by the Phase 0.3 type transition (`requirements` → `implementation`). On
resume, read it with a fallback to the pre-transition top-level shape:
`jq -r '.requirements.branches.base // .branches.base'` — Phase 5.2's PR
target depends on this resolving correctly.

`ticket` is the key used as the commit and PR-title prefix, or `null` when the run has none.
`ticket_asked` is `true` once Phase 3.0 has settled it, so a resumed run never asks again.

`handoff` is present only for a delivery-chain run (`/create-requirements --implement`, CL-160).
Phase 0.3 copies it verbatim from the requirements state; absent means no chain. Only
`plugin/shared/delivery-chain/chain-state.sh` writes `handoff.steps`, and nothing after
`/create-requirements` writes the four flags:

```json
"handoff": {
  "implement": true,
  "auto_approve": false,
  "auto_approve_recorded": false,
  "monitor": false,
  "status": "handed_off",
  "steps": {
    "requirements": {"status": "ended", "result": "clean | flagged | stopped | declined", "flags": [], "ended_at": "..."},
    "implement":    {"status": "started | ended", "result": "clean | qa_failed | gaps | tests_skipped | pr_failed | pr_skipped | head_moved | head_unknown | stopped", "target": "master", "started_at": "...", "ended_at": "..."},
    "pr_review":    {"status": "started | ended", "result": "clean | needs-human | cap-reached | not-converging | stopped",
                     "verdict": "approve", "reviewed_sha": "<40 hex>", "rounds": 1, "left_for_you": 0, "minor": 0,
                     "contested": 0, "unpushed": 0, "unpushed_at": "checkout | worktree", "started_at": "...", "ended_at": "..."},
    "monitor_pr":   {"status": "started | ended", "result": "ready_to_merge | awaiting_review | merged | closed | iteration_cap_hit | handed_off | blocked_needs_human | ci_stuck | ci_timeout | gh_failed",
                     "final_sha": "<40 hex>", "started_at": "...", "ended_at": "..."}
  }
}
```

Step records hold typed values only. `auto_approve_recorded` is a copy of `auto_approve` written
at the start; a hop where the two differ asks instead of going on.
