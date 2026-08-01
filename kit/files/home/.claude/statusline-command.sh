#!/bin/bash
# Claude Code status line — single line, 24-bit truecolor.
# Segments (dim-gray pipe separated):
#   <repo>  🌿 (branch)  <emoji> [20-block gradient bar] <pct>%  <cost>  +add/-del  🤖 <model>  💬 caveman:<mode>

input=$(cat)

# --- Payload fields (all guarded with defaults) ------------------------
model=$(echo "$input" | jq -r '.model.display_name // "Claude"')
total_input=$(echo "$input" | jq -r '.context_window.total_input_tokens // 0')
total_output=$(echo "$input" | jq -r '.context_window.total_output_tokens // 0')
cur_dir=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // empty')
cost_usd=$(echo "$input" | jq -r '.cost.total_cost_usd // 0')
lines_add=$(echo "$input" | jq -r '.cost.total_lines_added // 0')
lines_del=$(echo "$input" | jq -r '.cost.total_lines_removed // 0')

total_tokens=$((total_input + total_output))

# --- Colors ------------------------------------------------------------
RESET='\033[0m'
DIM='\033[2m'
BOLD='\033[1m'
rgb() { printf '\033[38;2;%d;%d;%dm' "$1" "$2" "$3"; }   # truecolor foreground
SEP="${DIM}\033[38;2;90;90;90m | ${RESET}"

# --- Repo name (bold yellow) -------------------------------------------
repo=""
if [ -n "$cur_dir" ] && [ -d "$cur_dir" ]; then
    repo=$(git -C "$cur_dir" rev-parse --show-toplevel 2>/dev/null)
    [ -n "$repo" ] && repo=$(basename "$repo") || repo=$(basename "$cur_dir")
fi
[ -z "$repo" ] && repo="repo"

# --- Git branch (bold cyan) --------------------------------------------
branch=""
if [ -n "$cur_dir" ] && [ -d "$cur_dir" ]; then
    branch=$(git -C "$cur_dir" symbolic-ref --quiet --short HEAD 2>/dev/null \
        || git -C "$cur_dir" rev-parse --short HEAD 2>/dev/null)
fi

# --- Context tokens (numeric, vs 100k ceiling) -------------------------
# Percentage is tokens against a 100k ceiling.
pct=$(awk -v n="$total_tokens" 'BEGIN{v=n/100000*100; if(v<0)v=0; if(v>100)v=100; printf "%d", int(v+0.5)}')

# Format token counts compactly: "42.0k", "1234".
fmt_tok() {
    awk -v n="$1" 'BEGIN{ if(n>=1000) printf "%.1fk", n/1000; else printf "%d", n }'
}
tok_used=$(fmt_tok "$total_tokens")
tok_max=$(fmt_tok 100000)

# --- Dynamic emoji by usage --------------------------------------------
if [ "$pct" -lt 20 ]; then emoji="🟢"
elif [ "$pct" -lt 70 ]; then emoji="⚡️"
elif [ "$pct" -lt 90 ]; then emoji="🔥"
else emoji="🚨"; fi

# --- Caveman mode ------------------------------------------------------
# Read the plugin's flag file with terminal-injection hardening:
#   refuse symlinks, cap 64 bytes, strip to [a-z0-9-], whitelist values.
caveman_level=""
FLAG="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/.caveman-active"
if [ -f "$FLAG" ] && [ ! -L "$FLAG" ]; then
    MODE=$(head -c 64 "$FLAG" 2>/dev/null | tr -d '\n\r' | tr '[:upper:]' '[:lower:]')
    MODE=$(printf '%s' "$MODE" | tr -cd 'a-z0-9-')
    case "$MODE" in
        off | lite | full | ultra | wenyan-lite | wenyan | wenyan-full | wenyan-ultra | commit | review | compress)
            caveman_level="$MODE" ;;
    esac
fi

# --- Cost + code velocity ----------------------------------------------
cost_fmt=$(awk -v c="$cost_usd" 'BEGIN{printf "$%.4f", c}')

# --- Assemble ----------------------------------------------------------
# No color anywhere except the code-velocity diff (+added green / -removed red).
SEP=" | "
line1="${emoji} ${tok_used}/${tok_max} ${pct}%"
line1+="${SEP}💰 ${cost_fmt}"
line1+="${SEP}$(rgb 0 200 80)+${lines_add}${RESET}$(rgb 220 40 20)/-${lines_del}${RESET}"
line1+="${SEP}🤖 ${model}"
[ -n "$caveman_level" ] && line1+="${SEP}💬 caveman:${caveman_level}"

line2="📁 ${repo}"
[ -n "$branch" ] && line2+="${SEP}🌿 ${branch}"

printf "%b\n%b\n" "$line1" "$line2"
