#!/usr/bin/env bash
#################
# JuicyGoose007 #
#################
set -euo pipefail

# One column on a workspace fills the screen, two columns split it in half.
# Three or more are left alone. Track window IDs as well as column counts so
# replacing a window still triggers a resize. Manual resizes otherwise stick.

skip_workspaces='["Gaming"]'

declare -A last_layout

relayout() {
    local workspaces focused wid count ids width applied signature id
    workspaces=$(niri msg --json workspaces) || return 0
    focused=$(niri msg --json focused-window | jq -r '.id // empty') || focused=""

    while read -r wid count ids; do
        signature="$count:$ids"
        [[ "${last_layout[$wid]:-}" == "$signature" ]] && continue
        last_layout[$wid]=$signature

        case $count in
            1) width="100%" ;;
            2) width="50%" ;;
            *) continue ;;
        esac

        # A window can close between the query and the resize. Forget the
        # layout on failure so the next event tries again.
        applied=1
        for id in $ids; do
            niri msg action set-window-width --id "$id" "$width" || applied=0
        done
        ((applied)) || unset "last_layout[$wid]"

        # Shrinking the columns keeps the focused one in place, which can leave
        # the other off-screen. Focusing it and back scrolls both into view.
        if [[ $count == 2 && " $ids " == *" $focused "* ]]; then
            for id in $ids; do
                [[ $id == "$focused" ]] && continue
                niri msg action focus-window --id "$id" || true
                niri msg action focus-window --id "$focused" || true
            done
        fi
    done < <(niri msg --json windows | jq -r --argjson ws "$workspaces" --argjson skip "$skip_workspaces" '
        [.[] | select((.is_floating | not) and .workspace_id != null and .layout.pos_in_scrolling_layout != null)] as $tiled
        | $ws[]
        | select(.name as $n | $skip | any(. == $n) | not)
        | .id as $wid
        | [$tiled[] | select(.workspace_id == $wid)]
        | group_by(.layout.pos_in_scrolling_layout[0])
        | map(.[0].id) | sort | map(tostring)
        | "\($wid) \(length) \(join(" "))"
    ')
}

niri msg --json event-stream | while read -r event; do
    case $event in
        '{"WindowsChanged"'* | '{"WindowOpenedOrChanged"'* | '{"WindowClosed"'* | '{"WindowLayoutsChanged"'*)
            relayout
            ;;
    esac
done

#################
# End of Script #
#################
