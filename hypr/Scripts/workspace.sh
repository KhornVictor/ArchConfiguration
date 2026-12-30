#!/bin/bash

DIRECTION="${1:-next}"

## Fetch active workspace and monitor info
ACTIVE_WS_JSON=$(hyprctl activeworkspace -j)
CURRENT_ID=$(echo "$ACTIVE_WS_JSON" | jq -r '.id // 1')
FOCUSED_MONITOR_NAME=$(echo "$ACTIVE_WS_JSON" | jq -r '.monitor // ""')
FOCUSED_MONITOR_ID=$(echo "$ACTIVE_WS_JSON" | jq -r '.monitorID // 0')

## Per-monitor debouncing (150ms)
LOCK_FILE="/tmp/hypr-workspace-${FOCUSED_MONITOR_ID}.lock"
NOW_MS=$(date +%s%3N)

if [ -f "$LOCK_FILE" ]; then
    LAST_MS=$(cat "$LOCK_FILE" 2>/dev/null)
    if [[ "$LAST_MS" =~ ^[0-9]+$ ]] && [ $((NOW_MS - LAST_MS)) -lt 150 ]; then
        exit 0
    fi
fi
echo "$NOW_MS" > "$LOCK_FILE"

## Function to dispatch workspace focus / move
apply_workspace() {
    local ws="$1"
    if [ "$DIRECTION" = "move-next" ] || [ "$DIRECTION" = "move-prev" ]; then
        hyprctl dispatch "hl.dsp.window.move({ workspace = $ws })"
        hyprctl dispatch "hl.dsp.focus({ workspace = $ws })"
    else
        hyprctl dispatch "hl.dsp.focus({ workspace = $ws })"
    fi
}

## 1. Get all active workspace IDs with open windows (>0) on the current monitor
mapfile -t ACTIVE_WITH_WINDOWS < <(hyprctl workspaces -j | jq -r '
    [ .[] | select((.monitor == "'"$FOCUSED_MONITOR_NAME"'" or .monitorID == '"$FOCUSED_MONITOR_ID"') and .id > 0 and .windows > 0) | .id ]
    | sort
    | unique
    | .[]
')

## If no workspaces have windows on this monitor, default to current or 1
if [ ${#ACTIVE_WITH_WINDOWS[@]} -eq 0 ]; then
    if [ "$CURRENT_ID" -gt 0 ]; then
        ACTIVE_WITH_WINDOWS=("$CURRENT_ID")
    else
        ACTIVE_WITH_WINDOWS=(1)
    fi
fi

## 2. Calculate the (n+1) empty workspace
MAX_ACTIVE="${ACTIVE_WITH_WINDOWS[-1]}"
EMPTY_WS=$((MAX_ACTIVE + 1))

## 3. Construct the loop set: all active workspaces + 1 empty workspace
# If 3 workspaces used -> loop is [1, 2, 3, 4]
# If n workspaces used -> loop is [w1, ..., wn, max+1]
mapfile -t LOOP_WS < <(printf "%s\n" "${ACTIVE_WITH_WINDOWS[@]}" "$EMPTY_WS" | sort -nu)
NUM_WS=${#LOOP_WS[@]}

## 4. Find where the current workspace is in the loop set
CURRENT_INDEX=-1
for i in "${!LOOP_WS[@]}"; do
    if [ "${LOOP_WS[$i]}" -eq "$CURRENT_ID" ]; then
        CURRENT_INDEX=$i
        break
    fi
done

## 5. Calculate target workspace index
if [ "$CURRENT_INDEX" -ne -1 ]; then
    if [ "$DIRECTION" = "next" ] || [ "$DIRECTION" = "move-next" ]; then
        TARGET_INDEX=$(( (CURRENT_INDEX + 1) % NUM_WS ))
    else
        TARGET_INDEX=$(( (CURRENT_INDEX - 1 + NUM_WS) % NUM_WS ))
    fi
    TARGET_ID="${LOOP_WS[$TARGET_INDEX]}"
else
    # Fallback if current workspace is outside the calculated loop
    if [ "$DIRECTION" = "next" ] || [ "$DIRECTION" = "move-next" ]; then
        TARGET_ID="${LOOP_WS[0]}"
        for ws in "${LOOP_WS[@]}"; do
            if [ "$ws" -gt "$CURRENT_ID" ]; then
                TARGET_ID="$ws"
                break
            fi
        done
    else
        TARGET_ID="${LOOP_WS[-1]}"
        for (( i=NUM_WS-1; i>=0; i-- )); do
            if [ "${LOOP_WS[$i]}" -lt "$CURRENT_ID" ]; then
                TARGET_ID="${LOOP_WS[$i]}"
                break
            fi
        done
    fi
fi

apply_workspace "$TARGET_ID"
