#!/bin/bash
# Claude Code status line. Prints context usage in Claude itself and, inside
# herdr, also reports this session to herdr:
#   $model, $ctx       sidebar (laid out and coloured in config.toml)
#   display name       title on the pane's frame
#   "needs you"        instead of "blocked"
# Account-wide usage limits are left in $usage for status.sh to show.
IFS=$'\t' read -r size used h5 h5_reset d7 d7_reset model < <(jq -r '[
    .context_window.context_window_size, .context_window.used_percentage,
    .rate_limits.five_hour.used_percentage, .rate_limits.five_hour.resets_at,
    .rate_limits.seven_day.used_percentage, .rate_limits.seven_day.resets_at,
    .model.display_name ] | map(. // "-") | @tsv')

if [[ $used == - ]]; then
  printf 'Context: -%% used / %s tokens' "$size"
else
  printf 'Context: %.0f%% used / %s tokens' "$used" "$size"
fi

[[ -n $HERDR_PANE_ID && -n $HERDR_BIN_PATH ]] || exit 0

# Every session reports the same account, but an idle one may hold old numbers:
# within a window usage only grows, so keep the highest; a later reset wins.
usage=$XDG_RUNTIME_DIR/herdr-claude-usage
keep() { # name percent reset
  [[ $2 != - && $3 != - ]] || return
  local pct reset
  read -r pct reset < "$usage.$1"
  if (( ${3%.*} > ${reset:-0} || (${3%.*} == ${reset:-0} && ${2%.*} > ${pct:-0}) )); then
    printf '%s %s\n' "${2%.*}" "${3%.*}" > "$usage.$1"
  fi
} 2>/dev/null
if [[ -n $XDG_RUNTIME_DIR ]]; then
  keep 5h "$h5" "$h5_reset"
  keep 7d "$d7" "$d7_reset"
fi

ctx=
if [[ $used != - ]]; then
  printf -v pct '%.0f' "$used"
  pies=(󰪞 󰪟 󰪠 󰪡 󰪢 󰪣 󰪤 󰪥) # one slice per 12.5%
  i=$(( pct * 8 / 100 )); (( i > 7 )) && i=7
  ctx="${pies[i]} $pct%"
fi
[[ $model == - ]] && model=
model=${model% (*} # "Opus 5.5 (1M context)" -> "Opus 5.5"; the sidebar gets just "Opus"

# Detached, so a slow or missing herdr never holds up Claude. Empty clears a token.
setsid -f "$HERDR_BIN_PATH" pane report-metadata "$HERDR_PANE_ID" \
  --source user:claude-statusline --agent claude \
  --display-agent "󰫢 Claude${model:+ $model}" --state-label "blocked=needs you" \
  --token "model=${model%% *}" --token "ctx=$ctx" >/dev/null 2>&1 </dev/null
