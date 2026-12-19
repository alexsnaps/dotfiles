#!/bin/bash
# Right side of herdr's tab bar: agents waiting for you, Claude usage limits,
# load and memory. Also refreshes $add / $del (uncommitted lines) per space.
# herdr shows the last line of output and strips colours, so this is plain text.
panes=$("$HERDR_BIN_PATH" pane list)

# $add / $del: from the first pane of each space that is inside a git repo.
jq -r '.result.panes[] | [.workspace_id, .foreground_cwd // .cwd] | @tsv' <<< "$panes" | {
  declare -A seen
  while IFS=$'\t' read -r ws cwd; do
    [[ -n ${seen[$ws]} ]] && continue
    stat=$(git --no-optional-locks -C "$cwd" diff --no-ext-diff --shortstat HEAD -- 2>/dev/null) || continue
    seen[$ws]=1
    [[ $stat =~ ([0-9]+)\ insertion ]] && add=+${BASH_REMATCH[1]} || add=
    [[ $stat =~ ([0-9]+)\ deletion ]] && del=−${BASH_REMATCH[1]} || del=
    "$HERDR_BIN_PATH" workspace report-metadata "$ws" --source user:status \
      --token "add=$add" --token "del=$del" >/dev/null 2>&1
  done
}

out=()
waiting=$(jq '[.result.panes[] | select(.agent_status == "blocked")] | length' <<< "$panes")
(( waiting )) && out+=("󰂚 $waiting need you")

limits=
for w in 5h 7d; do
  read -r pct reset 2>/dev/null < "$XDG_RUNTIME_DIR/herdr-claude-usage.$w" || continue
  (( reset > EPOCHSECONDS )) && limits+=" $w $pct%"
done 2>/dev/null
[[ -n $limits ]] && out+=("󰫢$limits")

read -r load _ < /proc/loadavg
out+=("󰓅 $load")
out+=("$(awk '/^MemTotal/{t=$2} /^MemAvailable/{a=$2} END{printf "󰍛 %.1fG", (t-a)/1048576}' /proc/meminfo)")

printf -v line '%s  ' "${out[@]}" # same separator as tab_bar_right_separator
printf '%s\n' "${line%  }"
