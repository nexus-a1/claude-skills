#!/usr/bin/env bash
# plugin/shared/delivery-chain/chain-state.sh
#
# The delivery chain's one reader and writer of `handoff.steps` in a work
# session's state.json (CL-160). The skills still write the hand-off flags and
# `handoff.status` themselves. /create-requirements, /implement, /pr-review and
# /monitor-pr each call it at their hand-off point; none of them reads or
# writes `handoff.steps` with jq itself, so the stop rules live here once.
#
# It also reads fields other skills write: identifier, status, branches.base and
# .feature, phases.qa_gate, gap_analysis, test, pr (pr_number, pr_url),
# worktree.enabled, stages.skeptic_validation and plan_review.
# tests/delivery-chain/01-chain-state.test pins each name against its writer.
#
# Run, never sourced, flag-first:
#
#   chain-state.sh --op decide        --state <state.json> --step <step>
#   chain-state.sh --op mark-started  --state <state.json> --step <step>
#   chain-state.sh --op mark-ended    --state <state.json> --step <step> --result <r> [--set key=value]...
#   chain-state.sh --op handoff-check --state <state.json>
#   chain-state.sh --op status        --state <state.json>
#   chain-state.sh --op next-step     --state <state.json>
#   chain-state.sh --op implement-result --state <state.json>
#   chain-state.sh --op verify-resume --state <state.json>
#   chain-state.sh --op target-base   --state <state.json>
#   chain-state.sh --op report        --state <state.json> [--reason <code>]
#   chain-state.sh --op attach        --work-dir <dir> --id <identifier> --pr <number>
#
# Steps: requirements, implement, pr_review, monitor_pr.
#
# Rules this file keeps (spec CL-160):
#   - Every value read back is checked against an enum or an anchored regex,
#     and anything unreadable or unknown counts as not clean (AC-2.5, AC-SEC-4).
#   - Step records hold typed values only: statuses, counts, shas, branch
#     names, timestamps, fixed codes. No free text (AC-SEC-5).
#   - No op writes handoff.auto_approve or handoff.auto_approve_recorded
#     (AC-SEC-3). `decide` compares the two on every hop (AC-SEC-7).
#   - Positional parameters are written braced: idioms here get copied into
#     skills, where a bare dollar-digit is replaced by an argument word.
#
# Exit codes: 0 ok, 20 refused (bad input or not a chain run), 30 system error.
# Decisions are printed as KEY=value lines; callers read the printed value.
set -euo pipefail

readonly EX_USER=20
readonly EX_SYS=30

readonly RE_PR='^[1-9][0-9]{0,9}$'
readonly RE_SHA='^[0-9a-f]{40}$'
readonly RE_ID='^[A-Z]+-[0-9]+-[a-z0-9-]+$'
readonly RE_BRANCH='^[A-Za-z0-9._/-]+$'
readonly RE_COUNT='^(0|[1-9][0-9]{0,5})$'
readonly RE_URL='^https://[A-Za-z0-9.-]+/[A-Za-z0-9._/-]+/pull/[0-9]+$'
readonly VERDICTS="approve request_changes needs_discussion ready_for_pr needs_fixes_first needs_major_rework"
readonly RE_FLAG='^(session-not-completed|skeptic-verdict|plan-review|spec-contract|auto-approve-changed|missing-(spec|plan|tasks)\.md)$'

_die() { echo "chain-state: ${1}" >&2; exit "${2:-$EX_USER}"; }

# _in <value> <word>... — exact membership.
_in() {
  local v="${1}" w; shift
  for w in "$@"; do [ "$v" = "$w" ] && return 0; done
  return 1
}

_branch_ok() {
  [[ "${1}" =~ $RE_BRANCH ]] && [[ "${1}" != -* ]] && [[ "${1}" != *..* ]]
}

_results() {
  case "${1}" in
    requirements) echo "clean flagged stopped declined" ;;
    implement) echo "clean qa_failed gaps tests_skipped pr_failed pr_skipped head_moved head_unknown stopped" ;;
    pr_review) echo "clean needs-human cap-reached not-converging stopped" ;;
    monitor_pr) echo "ready_to_merge awaiting_review merged closed iteration_cap_hit handed_off blocked_needs_human ci_stuck ci_timeout gh_failed" ;;
  esac
}

# Results after which the chain may go on.
_clean_results() {
  case "${1}" in
    requirements) echo "clean flagged" ;;
    implement|pr_review) echo "clean" ;;
    monitor_pr) echo "ready_to_merge awaiting_review" ;;
  esac
}

_step_ok() { _in "${1}" requirements implement pr_review monitor_pr; }

# _is_result <step> <value> / _is_clean <step> <value>
# shellcheck disable=SC2046 # the word lists are fixed, split on purpose
_is_result() { _in "${2}" $(_results "${1}"); }
# shellcheck disable=SC2046
_is_clean() { _in "${2}" $(_clean_results "${1}"); }

# _q <jq filter> — read from the state, empty on a missing value.
_q() { jq -r "${1} // empty | tostring" "$STATE" 2>/dev/null || true; }

_is_chain() { [ "$(jq -r '.handoff.implement == true' "$STATE" 2>/dev/null)" = true ]; }

# A chain is live only once hop 1 recorded a pass. Declined, stopped, or never
# reached (a session interrupted before Stage 4.12) is over: a later manual
# /implement is an ordinary run, so the hop-1 checks can never be skipped.
_chain_live() {
  _is_chain && _in "$(_q '.handoff.steps.requirements.result')" clean flagged
}
# Every op past hop 1 gates on _chain_live; only hop 1's own mark-ended uses _is_chain.

# auto_approve and its recorded copy must both be booleans and equal.
_approval_state() {
  local a r
  a="$(jq -r '.handoff.auto_approve | if type == "boolean" then tostring else "bad" end' "$STATE" 2>/dev/null || echo bad)"
  r="$(jq -r '.handoff.auto_approve_recorded | if type == "boolean" then tostring else "bad" end' "$STATE" 2>/dev/null || echo bad)"
  if [ "$a" = bad ] || [ "$r" = bad ] || [ "$a" != "$r" ]; then
    echo changed
  else
    echo "$a"
  fi
}

_now() { date -u +%Y-%m-%dT%H:%M:%SZ; }

# _write <jq filter> [jq args...] — atomic rewrite of the state file.
_write() {
  local filter="${1}" tmp; shift
  tmp="$(mktemp "${STATE}.XXXXXX")" || _die "cannot create a temp file next to $STATE" "$EX_SYS"
  # mktemp makes the file 0600; keep the state file's own mode.
  chmod "$(stat -c %a "$STATE" 2>/dev/null || stat -f %Lp "$STATE")" "$tmp" 2>/dev/null || true
  if jq "$@" "$filter" "$STATE" > "$tmp"; then
    mv "$tmp" "$STATE" || { rm -f "$tmp"; _die "cannot replace $STATE" "$EX_SYS"; }
  else
    rm -f "$tmp"
    _die "cannot update $STATE" "$EX_SYS"
  fi
}

_pr_number() {
  local n; n="$(_q '.phases.pr.pr_number')"
  if [[ "$n" =~ $RE_PR ]]; then echo "$n"; fi
}

_feature_branch() {
  local b; b="$(_q '.requirements.branches.feature // .branches.feature')"
  if _branch_ok "$b"; then echo "$b"; fi
}

_identifier() {
  local i; i="$(_q '.identifier')"
  if [[ "$i" =~ $RE_ID ]]; then echo "$i"; fi
}

# The PR's head must still be the local feature branch head when review starts
# (AC-2.3). Prints nothing when it is, else head_moved or head_unknown.
_head_check() {
  local pr_head local_head
  pr_head="$(gh pr view "${1}" --json headRefOid -q .headRefOid 2>/dev/null || true)"
  local_head="$(git rev-parse --verify -q "refs/heads/${2}" 2>/dev/null || true)"
  if ! [[ "$pr_head" =~ $RE_SHA ]] || ! [[ "$local_head" =~ $RE_SHA ]]; then
    echo head_unknown
  elif [ "$pr_head" != "$local_head" ]; then
    echo head_moved
  fi
}

# Record a stop found after /implement ended clean, so the report names it and
# a resume does not go past it.
_record_implement_stop() {
  # shellcheck disable=SC2016 # jq variables, not shell
  _write '.handoff.steps.implement.result = $r' --arg r "${1}"
}

op_decide() {
  if ! _step_ok "$STEP" || [ "$STEP" = requirements ]; then _die "--step must be implement, pr_review or monitor_pr"; fi
  if ! _chain_live; then
    printf 'STEP=%s\nCLEAN=false\nREASONS=not_chain\nNEXT=none\nACTION=none\n' "$STEP"
    return 0
  fi
  local reasons="" status result next approval clean=true action
  status="$(_q ".handoff.steps.${STEP}.status")"
  result="$(_q ".handoff.steps.${STEP}.result")"
  if [ -z "$status" ]; then
    reasons="not_recorded"
  elif [ "$status" != ended ]; then
    reasons="not_ended"
  elif ! _is_result "$STEP" "$result"; then
    reasons="bad_value"
  elif ! _is_clean "$STEP" "$result"; then
    reasons="$result"
  fi

  if [ -z "$reasons" ] && [ "$STEP" = implement ]; then
    local pr branch
    pr="$(_pr_number)"; branch="$(_feature_branch)"
    local stop=""
    if [ -z "$pr" ] || [ -z "$branch" ]; then
      reasons="bad_value"; stop=stopped
    else
      stop="$(_head_check "$pr" "$branch")"; reasons="$stop"
    fi
    [ -z "$stop" ] || _record_implement_stop "$stop"
  fi
  [ -z "$reasons" ] || clean=false

  case "$STEP" in
    implement) next=pr_review ;;
    pr_review)
      if [ "$(jq -r '.handoff.monitor == true' "$STATE" 2>/dev/null)" = true ]; then next=monitor_pr; else next=none; fi ;;
    *) next=none ;;
  esac

  approval="$(_approval_state)"
  if [ "$approval" = changed ]; then
    reasons="${reasons:+$reasons,}auto_approve_changed"
  fi

  if [ "$clean" = false ]; then
    action=stop
  elif [ "$next" = none ]; then
    action=end
  elif [ "$approval" = true ]; then
    action=go
  else
    action=ask
  fi
  printf 'STEP=%s\nCLEAN=%s\nREASONS=%s\nNEXT=%s\nACTION=%s\nPR=%s\n' \
    "$STEP" "$clean" "${reasons:-none}" "$next" "$action" "$(_pr_number)"
}

# The result of a finished /implement run, read from the phases it already
# records, so no prompt in /implement has to change to feed the chain.
op_implement_result() {
  local gate gap test pr
  gate="$(_q '.phases.qa_gate.gate_result')"
  gap="$(_q '.phases.gap_analysis.verdict')"
  test="$(_q '.phases.test.status')"
  pr="$(_pr_number)"
  if [ "$gate" != passed ]; then echo "IMPLEMENT_RESULT=qa_failed"
  elif [ "$gap" != COMPLETE ]; then echo "IMPLEMENT_RESULT=gaps"
  elif [ "$test" != completed ]; then echo "IMPLEMENT_RESULT=tests_skipped"
  elif [ -z "$pr" ]; then echo "IMPLEMENT_RESULT=pr_failed"
  else echo "IMPLEMENT_RESULT=clean"
  fi
}

op_mark_started() {
  if ! _step_ok "$STEP" || [ "$STEP" = requirements ]; then _die "--step must be implement, pr_review or monitor_pr"; fi
  _chain_live || _die "not a live chain run: no hop-1 pass recorded"
  # shellcheck disable=SC2016 # jq variables, not shell
  _write '.handoff.steps[$s] = {status: "started", started_at: $t}' --arg s "$STEP" --arg t "$(_now)"
  echo "MARKED=${STEP}:started"
}

op_mark_ended() {
  _step_ok "$STEP" || _die "--step must be requirements, implement, pr_review or monitor_pr"
  if [ "$STEP" = requirements ]; then _is_chain; else _chain_live; fi || _die "not a live chain run: no hop-1 pass recorded"
  _is_result "$STEP" "$RESULT" || _die "--result '$RESULT' is not a result of $STEP"
  local fields='{}' kv k v allowed
  case "$STEP" in
    requirements) allowed="flags" ;;
    implement) allowed="target" ;;
    pr_review) allowed="verdict reviewed_sha rounds left_for_you minor contested unpushed unpushed_at" ;;
    monitor_pr) allowed="final_sha" ;;
  esac
  for kv in "${SETS[@]+"${SETS[@]}"}"; do
    k="${kv%%=*}"; v="${kv#*=}"
    [ "$k" != "$kv" ] || _die "--set needs key=value"
    # shellcheck disable=SC2086
    _in "$k" $allowed || _die "--set $k is not a field of $STEP"
    case "$k" in
      flags)
        local f arr='[]'
        if [ "$v" != none ] && [ -n "$v" ]; then
          local -a parts
          IFS=',' read -ra parts <<< "$v"
          for f in "${parts[@]}"; do
            [ -n "$f" ] || continue
            [[ "$f" =~ $RE_FLAG ]] || _die "--set flags: '$f' is not a hand-off flag"
            arr="$(jq -c --arg f "$f" '. + [$f]' <<< "$arr")"
          done
        fi
        fields="$(jq -c --argjson a "$arr" '. + {flags: $a}' <<< "$fields")" ;;
      target)
        # Report-only: a name the shape check refuses is dropped, never a reason to lose the result.
        if _branch_ok "$v"; then fields="$(jq -c --arg v "$v" '. + {target: $v}' <<< "$fields")"
        else echo "WARN: --set target dropped: not a plain branch name" >&2; fi ;;
      verdict)
        # shellcheck disable=SC2086
        _in "$v" $VERDICTS || _die "--set verdict: unknown verdict"
        fields="$(jq -c --arg v "$v" '. + {verdict: $v}' <<< "$fields")" ;;
      reviewed_sha|final_sha)
        [[ "$v" =~ $RE_SHA ]] || _die "--set $k: not a full commit sha"
        fields="$(jq -c --arg k "$k" --arg v "$v" '. + {($k): $v}' <<< "$fields")" ;;
      unpushed_at)
        _in "$v" checkout worktree || _die "--set unpushed_at: checkout or worktree"
        fields="$(jq -c --arg v "$v" '. + {unpushed_at: $v}' <<< "$fields")" ;;
      *)
        [[ "$v" =~ $RE_COUNT ]] || _die "--set $k: not a count"
        fields="$(jq -c --arg k "$k" --argjson v "$v" '. + {($k): $v}' <<< "$fields")" ;;
    esac
  done
  # shellcheck disable=SC2016 # jq variables, not shell
  _write '.handoff.steps[$s] = ((.handoff.steps[$s] // {}) | {started_at} | with_entries(select(.value != null)))
            + $f + {status: "ended", result: $r, ended_at: $t}' \
    --arg s "$STEP" --arg r "$RESULT" --arg t "$(_now)" --argjson f "$fields"
  echo "MARKED=${STEP}:ended:${RESULT}"
}

# The first hop, /create-requirements to /implement: what the session asked for
# and every reason the hand-off may not go by itself. The documents are read
# from the state file's own directory. Every check fails closed.
op_handoff_check() {
  local d flags="" f
  d="$(dirname -- "$STATE")"
  jq -r '"HANDOFF_IMPLEMENT=\(.handoff.implement == true)",
         "HANDOFF_AUTO_APPROVE=\(.handoff.auto_approve == true)",
         "HANDOFF_STATUS=\(.handoff.status // "none" | if IN("none", "declined", "handed_off") then . else "bad" end)"' "$STATE"
  [ "$(_q '.status')" = completed ] || flags="$flags session-not-completed"
  _in "$(_q '.stages.skeptic_validation.verdict')" approved conditional_resolved || flags="$flags skeptic-verdict"
  _in "$(jq -r 'if .stages.plan_review then (.stages.plan_review.outcome // "unfinished") else "none" end' "$STATE" 2>/dev/null)" none passed \
    || flags="$flags plan-review"
  for f in spec.md plan.md tasks.md; do
    [ -s "$d/$f" ] || flags="$flags missing-$f"
  done
  # The same line /implement greps for; validator C10 keeps the copies equal.
  grep -qE '^AC-E2E-SCOPE:\s*(required|not-required)\s*$' "$d/spec.md" 2>/dev/null || flags="$flags spec-contract"
  # The approval choice must still match the copy recorded at the start (AC-SEC-7).
  _in "$(_approval_state)" true false || flags="$flags auto-approve-changed"
  flags="${flags# }"
  echo "FLAGS=${flags:-none}"
}

# Everything a skill needs to know about the chain, in one read, so no skill
# re-codes these rules: is this a live chain run, may clean hops go without
# asking (CHAIN_APPROVAL is true, false or changed), and which step is next.
op_status() {
  local run=false approval
  approval="$(_approval_state)"
  _chain_live && run=true
  echo "CHAIN_RUN=$run"
  echo "CHAIN_APPROVAL=$approval"
  if [ "$run" = true ] && [ "$approval" = true ]; then echo "CHAIN_AUTO_APPROVE=true"; else echo "CHAIN_AUTO_APPROVE=false"; fi
  op_next_step
  # Which step a stopped chain stopped at, so the caller can offer the right way on.
  echo "CHAIN_STOPPED_AT=${STOPPED_AT:-none}"
}

op_next_step() {
  if ! _chain_live; then echo "CHAIN_NEXT_STEP=none"; return 0; fi
  local steps="implement pr_review" s status result
  [ "$(jq -r '.handoff.monitor == true' "$STATE" 2>/dev/null)" = true ] && steps="$steps monitor_pr"
  for s in $steps; do
    status="$(_q ".handoff.steps.${s}.status")"
    result="$(_q ".handoff.steps.${s}.result")"
    if [ "$status" != ended ]; then echo "CHAIN_NEXT_STEP=$s"; return 0; fi
    if ! _is_clean "$s" "$result"; then STOPPED_AT="$s"; echo "CHAIN_NEXT_STEP=stopped"; return 0; fi
  done
  echo "CHAIN_NEXT_STEP=done"
}

op_verify_resume() {
  local pr branch state number
  pr="$(_q '.phases.pr.pr_number')"
  if [ -z "$pr" ]; then echo "RESUME_CHECK=ok"; return 0; fi
  branch="$(_feature_branch)"
  if ! [[ "$pr" =~ $RE_PR ]] || [ -z "$branch" ]; then echo "RESUME_CHECK=bad_state"; return 0; fi
  state="$(gh pr view "$pr" --json state -q .state 2>/dev/null || true)"
  if [ "$state" != OPEN ]; then echo "RESUME_CHECK=pr_not_open"; return 0; fi
  number="$(gh pr view "$branch" --json number -q .number 2>/dev/null || true)"
  if [ "$number" != "$pr" ]; then echo "RESUME_CHECK=pr_mismatch"; return 0; fi
  if ! git ls-remote --exit-code --heads origin "$branch" >/dev/null 2>&1; then
    echo "RESUME_CHECK=branch_missing"; return 0
  fi
  # A review that never started is a first hand-off, so the head check applies.
  # One that started and was interrupted may have pushed fixes: it just reruns.
  if _chain_live && [ -z "$(_q '.handoff.steps.pr_review.status')" ] && [ "$(_q '.handoff.steps.implement.result')" = clean ]; then
    local moved; moved="$(_head_check "$pr" "$branch")"
    if [ -n "$moved" ]; then
      _record_implement_stop "$moved"
      echo "RESUME_CHECK=$moved"; return 0
    fi
  fi
  echo "RESUME_CHECK=ok"
  echo "RESUME_PR=$pr"
}

op_target_base() {
  local base
  # Only an auto-approved chain answers the target question (AC-1.5).
  if ! _chain_live || [ "$(_approval_state)" != true ]; then echo "TARGET_BASE="; return 0; fi
  base="$(_q '.requirements.branches.base // .branches.base')"
  # /implement always proposes the recorded base, so the check is: a plain,
  # well-formed name that exists on the remote.
  base="${base#origin/}"
  if [ -z "$base" ] || ! _branch_ok "$base"; then echo "TARGET_BASE="; return 0; fi
  if ! git ls-remote --exit-code --heads origin "$base" >/dev/null 2>&1; then echo "TARGET_BASE="; return 0; fi
  echo "TARGET_BASE=$base"
}

_label() { case "${1}" in pr_review) echo pr-review ;; monitor_pr) echo monitor-pr ;; *) echo "${1}" ;; esac; }

op_report() {
  if [ -n "$REASON" ]; then
    _in "$REASON" pr_not_open pr_mismatch branch_missing bad_state head_moved head_unknown || _die "--reason '$REASON' is not a resume check code"
  fi
  local id outcome="" s status result flags
  id="$(_identifier)"
  for s in requirements implement pr_review monitor_pr; do
    status="$(_q ".handoff.steps.${s}.status")"
    result="$(_q ".handoff.steps.${s}.result")"
    [ -n "$status" ] || continue
    if [ "$status" != ended ]; then
      outcome="interrupted at $(_label "$s")"; break
    fi
    if ! _is_result "$s" "$result"; then
      outcome="stopped at $(_label "$s"): unreadable result"; break
    fi
    if ! _is_clean "$s" "$result"; then
      flags="$(jq -r --arg s "$s" --arg re "$RE_FLAG" '[.handoff.steps[$s].flags[]? | strings | select(test($re))] | join(", ")' "$STATE" 2>/dev/null || true)"
      outcome="stopped at $(_label "$s"): ${result}${flags:+ (${flags})}"; break
    fi
    outcome="ended clean after $(_label "$s")"
  done
  # A clean step whose next step never started: the developer stopped at the hand-off.
  if [[ "$outcome" == "ended clean after"* ]]; then
    local nxt; nxt="$(op_next_step)"; nxt="${nxt#CHAIN_NEXT_STEP=}"
    _in "$nxt" implement pr_review monitor_pr && outcome="${outcome}; $(_label "$nxt") not started"
  fi
  [ -n "$REASON" ] && outcome="stopped before resuming: ${REASON}"
  [ -n "$outcome" ] || outcome="not started"

  local pr url target line_pr
  pr="$(_pr_number)"; url="$(_q '.phases.pr.pr_url')"
  [[ "$url" =~ $RE_URL ]] || url=""
  target="$(_q '.handoff.steps.implement.target')"
  _branch_ok "$target" || target=""
  if [ -n "$pr" ]; then
    line_pr="#${pr}${url:+ ${url}}${target:+ → ${target}}"
  else
    line_pr="no PR yet"
  fi

  local line_review line_open="" r v n
  r="$(_q '.handoff.steps.pr_review.result')"
  if [ "$(_q '.handoff.steps.pr_review.status')" = ended ] && _is_result pr_review "$r"; then
    v="$(_q '.handoff.steps.pr_review.verdict')"
    # shellcheck disable=SC2086
    _in "$v" $VERDICTS || v="unknown"
    n="$(_q '.handoff.steps.pr_review.rounds')"; [[ "$n" =~ $RE_COUNT ]] || n="?"
    line_review="verdict ${v}, status ${r}, ${n} round(s)"
    local lf mi co
    lf="$(_q '.handoff.steps.pr_review.left_for_you')"; [[ "$lf" =~ $RE_COUNT ]] || lf="?"
    mi="$(_q '.handoff.steps.pr_review.minor')"; [[ "$mi" =~ $RE_COUNT ]] || mi="?"
    co="$(_q '.handoff.steps.pr_review.contested')"; [[ "$co" =~ $RE_COUNT ]] || co="?"
    line_open="${lf} left for you, ${mi} minor, ${co} contested"
  else
    line_review="not reached"
  fi

  local up at line_up branch
  up="$(_q '.handoff.steps.pr_review.unpushed')"
  at="$(_q '.handoff.steps.pr_review.unpushed_at')"
  branch="$(_feature_branch)"
  if [[ "$up" =~ $RE_COUNT ]] && [ "$up" != 0 ]; then
    case "$at" in worktree) at="kept worktree" ;; checkout) at="main checkout" ;; *) at="unknown location" ;; esac
    line_up="${up} commit(s) in the ${at}${branch:+, branch ${branch}}"
  elif [ -n "$(_q '.handoff.steps.implement.status')" ] && [ "$(_q '.handoff.steps.pr_review.status')" != ended ] && [ -n "$branch" ]; then
    # No review record yet: count what /implement left unpushed, or say it is unknown.
    up="$(git rev-list --count "refs/remotes/origin/${branch}..refs/heads/${branch}" 2>/dev/null || true)"
    if [ "$up" = 0 ]; then line_up="none"
    elif [[ "$up" =~ $RE_COUNT ]]; then
      at="main checkout"; [ "$(jq -r '.worktree.enabled == true' "$STATE" 2>/dev/null)" = true ] && at="kept worktree"
      line_up="${up} commit(s) in the ${at}, branch ${branch}"
    else line_up="unknown — check branch ${branch}"
    fi
  elif [ "$up" != 0 ] && [ "$(_q '.handoff.steps.pr_review.status')" = ended ]; then
    # The review ended without a count (a Cancel, an early stop): unknown, not zero.
    line_up="unknown${branch:+ — check branch ${branch}}"
  else
    line_up="none"
  fi

  local line_ci m fs rs
  m="$(_q '.handoff.steps.monitor_pr.result')"
  if [ "$(_q '.handoff.steps.monitor_pr.status')" = ended ] && _is_result monitor_pr "$m"; then
    line_ci="$m"
    _in "$m" merged closed && line_ci="$m (outside event)"
    fs="$(_q '.handoff.steps.monitor_pr.final_sha')"; rs="$(_q '.handoff.steps.pr_review.reviewed_sha')"
    if [[ "$fs" =~ $RE_SHA ]] && [[ "$rs" =~ $RE_SHA ]] && [ "$fs" != "$rs" ]; then
      line_ci="${line_ci}; final head ${fs:0:7} differs from reviewed ${rs:0:7}"
    fi
  else
    line_ci="not watched"
  fi

  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo "Delivery chain: ${id:-unknown}"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo "Outcome:   ${outcome}"
  echo "PR:        ${line_pr}"
  echo "Review:    ${line_review}"
  [ -z "$line_open" ] || echo "Open:      ${line_open}"
  echo "Unpushed:  ${line_up}"
  echo "CI:        ${line_ci}"
  [ "$(_approval_state)" != changed ] || echo "Approval:  auto_approve_changed — the approval choice no longer matches the one recorded at the start"
  echo "Archiving: left to you${id:+ — /archive-requirements ${id}}"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
}

# Find the chain session a later step was started for: the identifier and PR
# number are checked here, and the state must name that same PR. Prints
# CHAIN_OK=yes and CHAIN_STATE=<path>, or CHAIN_OK=no with a fixed reason.
op_attach() {
  [[ "$CHAIN_ID" =~ $RE_ID ]] || { echo "CHAIN_OK=no (bad identifier)"; return 0; }
  [[ "$PR_ARG" =~ $RE_PR ]] || { echo "CHAIN_OK=no (bad PR number)"; return 0; }
  if [ -z "$WORK_DIR_ARG" ] || [ ! -d "$WORK_DIR_ARG" ]; then echo "CHAIN_OK=no (no work directory)"; return 0; fi
  STATE="$WORK_DIR_ARG/$CHAIN_ID/state.json"
  # A symlinked session folder could point writes outside the work directory.
  if [ ! -L "$WORK_DIR_ARG/$CHAIN_ID" ] && [ -f "$STATE" ] && [ ! -L "$STATE" ] && _chain_live && [ "$(_pr_number)" = "$PR_ARG" ]; then
    echo "CHAIN_OK=yes"
    echo "CHAIN_STATE=$STATE"
  else
    echo "CHAIN_OK=no (no chain session for this PR)"
  fi
}

command -v jq >/dev/null 2>&1 || _die "jq is required" "$EX_SYS"

STOPPED_AT=""
OP="" STATE="" STEP="" RESULT="" REASON="" WORK_DIR_ARG="" CHAIN_ID="" PR_ARG=""
SETS=()
while [ $# -gt 0 ]; do
  case "${1}" in
    --op|--state|--step|--result|--reason|--set|--work-dir|--id|--pr)
      [ $# -ge 2 ] || _die "${1} needs a value"
      case "${1}" in
        --op) OP="${2}" ;; --state) STATE="${2}" ;; --step) STEP="${2}" ;;
        --result) RESULT="${2}" ;; --reason) REASON="${2}" ;;
        --set) SETS+=("${2}") ;; --work-dir) WORK_DIR_ARG="${2}" ;;
        --id) CHAIN_ID="${2}" ;; --pr) PR_ARG="${2}" ;;
      esac
      shift 2 ;;
    *) _die "unknown argument '${1}'" ;;
  esac
done

if [ "$OP" = attach ]; then op_attach; exit 0; fi

[ -n "$STATE" ] || _die "--state <state.json> is required"
{ [ -f "$STATE" ] && [ ! -L "$STATE" ]; } || _die "not a regular file: '$STATE'"
# A symlinked session folder would send every write outside the work directory.
[ ! -L "$(dirname -- "$STATE")" ] || _die "the session folder is a symlink: '$STATE'"
jq empty "$STATE" 2>/dev/null || _die "not valid JSON: '$STATE'" "$EX_SYS"

case "$OP" in
  decide) op_decide ;;
  mark-started) op_mark_started ;;
  mark-ended) op_mark_ended ;;
  handoff-check) op_handoff_check ;;
  status) op_status ;;
  next-step) op_next_step ;;
  implement-result) op_implement_result ;;
  verify-resume) op_verify_resume ;;
  target-base) op_target_base ;;
  report) op_report ;;
  *) _die "unknown --op '$OP'" ;;
esac
