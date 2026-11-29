internal="eDP-1"

# Lid state: from the bindl argument, or read it (login / reload / hotplug)
lid="${1:-}"
if [ -z "$lid" ]; then
  if grep -q closed /proc/acpi/button/lid/*/state; then lid=closed; else lid=open; fi
fi

monitors=$(hyprctl monitors all -j)
externals=$(jq --arg i "$internal" '
  [ .[] | select(.name != $i and (.name | test("^(FALLBACK|HEADLESS)") | not) and (.disabled | not)) ]
  | length' <<<"$monitors")
internal_on=$(jq --arg i "$internal" 'any(.[]; .name == $i and (.disabled | not))' <<<"$monitors")

if [ "$lid" = closed ] && [ "$externals" -gt 0 ]; then
  if [ "$internal_on" = true ]; then
    hyprctl keyword monitor "$internal, disable"
  fi
elif [ "$internal_on" = false ]; then
  hyprctl keyword monitor "eDP-1, 1920x1200@60, 0x0, 1"
fi
