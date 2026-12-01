monitors=$(hyprctl monitors all -j)

internal=$(jq -r 'first(.[] | select(.name | test("^eDP")) | .name) // empty' <<<"$monitors")
[ -n "$internal" ] || exit 0

state="${XDG_RUNTIME_DIR:-/tmp}/clamshell-$internal.rule"
monitor() {
  out=$(hyprctl eval "hl.monitor({ $1 })")
  [ "$out" = ok ] || { echo "clamshell: hl.monitor({ $1 }): $out" >&2; exit 1; }
}

# Lid state: from the bindl argument, or read it (login / reload / hotplug)
lid="${1:-}"
if [ -z "$lid" ]; then
  if grep -qs closed /proc/acpi/button/lid/*/state; then lid=closed; else lid=open; fi
fi

externals=$(jq --arg i "$internal" '
  [ .[] | select(.name != $i and (.name | test("^(FALLBACK|HEADLESS)") | not) and (.disabled | not)) ]
  | length' <<<"$monitors")
internal_on=$(jq --arg i "$internal" 'any(.[]; .name == $i and (.disabled | not))' <<<"$monitors")

if [ "$lid" = closed ] && [ "$externals" -gt 0 ]; then
  if [ "$internal_on" = true ]; then
    jq -r --arg i "$internal" '.[] | select(.name == $i)
      | "output = \"\(.name)\", mode = \"\(.width)x\(.height)@\(.refreshRate)\", position = \"\(.x)x\(.y)\", scale = \(.scale), disabled = false"' \
      <<<"$monitors" >"$state"
    monitor "output = \"$internal\", disabled = true"
  fi
elif [ "$internal_on" = false ]; then
  if [ -s "$state" ]; then
    monitor "$(<"$state")"
  else
    # never seen enabled this session (e.g. logged in lid closed): native mode
    monitor "output = \"$internal\", mode = \"preferred\", position = \"auto\", scale = 1, disabled = false"
  fi
fi
