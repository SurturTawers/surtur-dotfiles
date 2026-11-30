#!/bin/sh
# Claude Code hook -> tmux: marks the tmux window running a Claude session with its state,
# shown as an icon in the status bar (see .tmux.catppuccin.conf).
#
#   claude-status.sh working   prompt submitted                       (UserPromptSubmit)
#   claude-status.sh resume    tool ran; back to working if it was waiting  (PostToolUse)
#   claude-status.sh notify    needs approval/input; rings the bell   (Notification)
#   claude-status.sh done      finished its turn, ready for review    (Stop)
#   claude-status.sh clear     session started/ended                  (SessionStart/SessionEnd)
#
# Does nothing outside tmux (unless the session is attached from a tmux pane, see below).
# Always exits 0 so it can never block Claude.

command -v tmux >/dev/null 2>&1 || exit 0

# Sessions run by Claude's background daemon and viewed with `claude attach <id>` from a tmux
# pane fire their hooks outside tmux (no TMUX_PANE). Find the pane through the session id the
# hook gets on stdin: the pane whose tty runs `claude attach <first 8 chars of the id>`.
if [ -z "$TMUX_PANE" ] && [ ! -t 0 ]; then
  sid=$(sed -n 's/.*"session_id" *: *"\([0-9a-f-]*\)".*/\1/p' | head -n1)
  short=$(printf '%s' "$sid" | cut -c1-8)
  if [ -n "$short" ]; then
    tty=$(ps -eo tty=,args= | awk -v id="$short" '$2 ~ /claude$/ && $3 == "attach" && index($4, id) == 1 { print $1; exit }')
    [ -n "$tty" ] && [ "$tty" != "?" ] &&
      TMUX_PANE=$(tmux list-panes -a -F '#{pane_tty} #{pane_id}' 2>/dev/null | awk -v t="/dev/$tty" '$1 == t { print $2; exit }')
  fi
fi
[ -n "$TMUX_PANE" ] || exit 0

get_state() { tmux show-options -wqv -t "$TMUX_PANE" @claude_state 2>/dev/null; }
set_state() { tmux set-option -wq -t "$TMUX_PANE" @claude_state "$1" 2>/dev/null; }

case "$1" in
  working)
    set_state working
    ;;
  resume)
    [ "$(get_state)" = waiting ] && set_state working
    ;;
  notify)
    # Claude also sends idle reminders after it finished; keep those as "done"
    [ "$(get_state)" = done ] && exit 0
    set_state waiting
    # ring the bell from the Claude pane so tmux flags the window (and Ghostty can alert)
    tty=$(tmux display-message -p -t "$TMUX_PANE" '#{pane_tty}' 2>/dev/null)
    [ -n "$tty" ] && [ -w "$tty" ] && printf '\a' >"$tty"
    ;;
  done)
    set_state done
    ;;
  clear)
    tmux set-option -wqu -t "$TMUX_PANE" @claude_state 2>/dev/null
    ;;
esac
exit 0
