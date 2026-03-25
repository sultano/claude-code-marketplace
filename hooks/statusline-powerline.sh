#!/bin/bash

# Powerline-style status line for Claude Code
# Color scheme: Muted terracotta -> Dark -> Dusty purple gradient

input=$(cat)

cwd=$(echo "$input" | jq -r '.workspace.current_dir // empty')
folder=$(basename "$cwd")
model=$(echo "$input" | jq -r '.model.display_name // empty')

git_branch=$(cd "$cwd" 2>/dev/null && git -c core.useBuiltinFSMonitor=false branch --show-current 2>/dev/null)

# Get git stats (lines added/removed)
git_added=0
git_removed=0
if [ -n "$git_branch" ]; then
  stats=$(cd "$cwd" 2>/dev/null && git diff --numstat 2>/dev/null | awk '{a+=$1; r+=$2} END {print a, r}')
  git_added=$(echo "$stats" | awk '{print $1}')
  git_removed=$(echo "$stats" | awk '{print $2}')
  [ -z "$git_added" ] && git_added=0
  [ -z "$git_removed" ] && git_removed=0
fi

# Billing mode: Detects API billing from CLAUDE_CODE_USE_VERTEX
# Defaults to subscription billing for Claude Max subscribers
is_api_billing=false
if [ "${CLAUDE_CODE_USE_VERTEX}" = "1" ]; then
  is_api_billing=true
fi

# Get session cost for display
session_cost=$(echo "$input" | jq -r '.cost.total_cost_usd // 0')
cost_display=""
if [ "$session_cost" != "0" ] && [ "$session_cost" != "null" ] && [ -n "$session_cost" ]; then
  if (( $(echo "$session_cost > 0" | bc -l 2>/dev/null) )); then
    cost_display=$(printf "\$%.2f" "$session_cost")
  fi
fi

# Get timing information
total_duration_ms=$(echo "$input" | jq -r '.cost.total_duration_ms // 0')
api_duration_ms=$(echo "$input" | jq -r '.cost.total_api_duration_ms // 0')

# Convert ms to human readable format
format_duration() {
  local ms=$1
  local seconds=$((ms / 1000))
  local minutes=$((seconds / 60))
  local hours=$((minutes / 60))

  if [ "$hours" -gt 0 ]; then
    local rem_min=$((minutes % 60))
    echo "${hours}h ${rem_min}m"
  elif [ "$minutes" -gt 0 ]; then
    echo "${minutes}m"
  else
    echo "${seconds}s"
  fi
}

total_duration_fmt=$(format_duration "$total_duration_ms")
api_duration_fmt=$(format_duration "$api_duration_ms")

# Get context usage
ctx_pct=""
ctx_tokens=""
current=$(echo "$input" | jq -r '.context_window.current_usage.input_tokens // 0')
cache_create=$(echo "$input" | jq -r '.context_window.current_usage.cache_creation_input_tokens // 0')
cache_read=$(echo "$input" | jq -r '.context_window.current_usage.cache_read_input_tokens // 0')
size=$(echo "$input" | jq -r '.context_window.context_window_size // 0')

if [ "$size" -gt 0 ] 2>/dev/null; then
  total=$((current + cache_create + cache_read))
  # Abbreviated format for context window size
  if [ "$size" -ge 1000000 ]; then
    size_abbr=$(awk "BEGIN {printf \"%.0fM\", $size/1000000}")
  elif [ "$size" -ge 1000 ]; then
    size_abbr=$(awk "BEGIN {printf \"%.0fK\", $size/1000}")
  else
    size_abbr="$size"
  fi
  # Only show if we have actual token usage
  if [ "$total" -gt 0 ]; then
    ctx_pct=$((total * 100 / size))
    # Abbreviated format for token count
    if [ "$total" -ge 1000000 ]; then
      ctx_tokens_abbr=$(awk "BEGIN {printf \"%.1fM\", $total/1000000}")
    elif [ "$total" -ge 1000 ]; then
      ctx_tokens_abbr=$(awk "BEGIN {printf \"%.1fK\", $total/1000}")
    else
      ctx_tokens_abbr="$total"
    fi
  fi
fi

# Colors
BG_CORAL="\033[48;2;201;120;110m"
FG_CORAL="\033[38;2;201;120;110m"
FG_DARK_TEXT="\033[38;2;45;45;45m"

BG_DARK="\033[48;2;61;61;74m"
FG_DARK_BG="\033[38;2;61;61;74m"
FG_LIGHT="\033[38;2;200;200;200m"
FG_GREEN="\033[38;2;130;200;130m"
FG_RED="\033[38;2;200;120;120m"

# Segment 3: Brighter teal (#6fb5b5)
BG_TEAL="\033[48;2;111;181;181m"
FG_TEAL="\033[38;2;111;181;181m"

# Segment 4: Brighter blue (#7a9dc9)
BG_BLUE="\033[48;2;122;157;201m"
FG_BLUE="\033[38;2;122;157;201m"

# Segment 5: Muted green for timing
BG_GREEN="\033[48;2;130;170;130m"
FG_GREEN_BG="\033[38;2;130;170;130m"

SEP=""
RESET="\033[0m"

# New segment color for billing mode
BG_PURPLE="\033[48;2;155;124;182m"
FG_PURPLE="\033[38;2;155;124;182m"

# Icons
ICON_BILLING="◎"
ICON_FOLDER="◈"
ICON_GIT="ψ"
ICON_MODEL="⚡"
ICON_TOKENS="⏱"
ICON_COST="◎"
ICON_TIME="⧗"

output=""

# Segment 1: Billing mode (Purple)
billing_label="sub"
if [ "$is_api_billing" = true ]; then
  billing_label="api"
fi
output+="${BG_PURPLE}${FG_DARK_TEXT} ${ICON_BILLING} ${billing_label} "

# Sep: Purple to Coral
output+="${BG_CORAL}${FG_PURPLE}${SEP}"

# Segment 2: Folder (Terracotta)
output+="${FG_DARK_TEXT} ${ICON_FOLDER} ${folder} "

# Sep: Coral to Dark
output+="${BG_DARK}${FG_CORAL}${SEP}"

# Segment 3: Git branch (Slate) - always show
if [ -n "$git_branch" ]; then
  output+="${FG_LIGHT} ${ICON_GIT} ${git_branch}"
  if [ "$git_added" -gt 0 ] || [ "$git_removed" -gt 0 ]; then
    output+=" ${FG_GREEN}+${git_added} ${FG_RED}-${git_removed}"
  fi
  output+=" "
else
  # Not in a git repo - show placeholder
  output+="${FG_LIGHT} ${ICON_GIT} no repo "
fi
# Sep: Dark to Teal
output+="${BG_TEAL}${FG_DARK_BG}${SEP}"

# Segment 4: Model (Teal)
model_lower=$(echo "$model" | tr '[:upper:]' '[:lower:]')
output+="${FG_DARK_TEXT} ${ICON_MODEL} ${model_lower} "

# Segment 5: Context/Cost - conditional on billing mode
if [ "$is_api_billing" = true ] && [ -n "$ctx_tokens_abbr" ]; then
  # API billing: show spend + abbreviated token count
  output+="${BG_BLUE}${FG_TEAL}${SEP}"
  output+="${FG_DARK_TEXT} ${ICON_COST} ${cost_display} (${ctx_tokens_abbr} tokens) "
  # Segment 6: Timing (after blue)
  output+="${BG_GREEN}${FG_BLUE}${SEP}"
elif [ -n "$ctx_tokens_abbr" ]; then
  # Subscription: show token usage as fraction with percentage
  output+="${BG_BLUE}${FG_TEAL}${SEP}"
  output+="${FG_DARK_TEXT} ${ICON_TOKENS} ${ctx_tokens_abbr} / ${size_abbr} tokens (${ctx_pct}%) "
  # Segment 6: Timing (after blue)
  output+="${BG_GREEN}${FG_BLUE}${SEP}"
else
  # No token data - skip blue, go directly to timing
  output+="${BG_GREEN}${FG_TEAL}${SEP}"
fi

# Segment 6: Timing content
output+="${FG_DARK_TEXT} ${ICON_TIME} ${total_duration_fmt} (${api_duration_fmt} api) "
output+="${RESET}${FG_GREEN_BG}${SEP}"
output+="${RESET}"

printf "%b" "$output"
