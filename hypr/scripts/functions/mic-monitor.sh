#!/bin/bash
# Toggle listening to the mic (PCM2900C, mic on the FR channel) through the
# PCM2900C headphones, mono FR -> both playback_FL and playback_FR.
#
# Usage: mic-monitor.sh [pavu|direct]
#   pavu   (default) source = pavucontrol's "Peak detect" stream for the mic
#          (PulseAudio Volume Control:monitor_FR) - requires pavucontrol open
#   direct source = raw ALSA capture_FR (what Zoom & co. see, bypassing pulse)
#
# Single toggle shared by both modes: if any mic-monitor link exists (from
# either mode) pressing either bind removes it; otherwise it enables <mode>.

mode=${1:-pavu}
dev='alsa_input.usb-BurrBrown_from_Texas_Instruments_USB_AUDIO_CODEC-00.analog-stereo'
out='alsa_output.usb-BurrBrown_from_Texas_Instruments_USB_AUDIO_CODEC-00.analog-stereo'

notify() { notify-send -a "mic-monitor" -t 2000 "Mic monitor" "$1" 2>/dev/null; echo "$1"; }

dump=$(pw-dump)

# port id by node.name + port.name
port_id() {
    jq -r --arg n "$1" --arg p "$2" '
        (map(select(.type=="PipeWire:Interface:Node" and .info.props["node.name"]==$n) | .id)) as $nodes
        | .[] | select(.type=="PipeWire:Interface:Port"
                       and (.info.props["node.id"] as $id | $nodes | index($id))
                       and .info.props["port.name"]==$p) | .id' <<<"$dump" | head -n1
}

capture_fr=$(port_id "$dev" capture_FR)
play_fl=$(port_id "$out" playback_FL)
play_fr=$(port_id "$out" playback_FR)

if [[ -z $capture_fr || -z $play_fl || -z $play_fr ]]; then
    notify "PCM2900C not found"; exit 1
fi

# Any existing monitor link (either mode) -> turn everything off.
# Sources: raw capture_FR, or any pavucontrol monitor_FR, feeding our playback ports.
existing=$(jq -r --argjson cap "$capture_fr" --argjson fl "$play_fl" --argjson fr "$play_fr" '
    (map(select(.type=="PipeWire:Interface:Node"
                and .info.props["node.name"]=="PulseAudio Volume Control") | .id)) as $pv
    | (map(select(.type=="PipeWire:Interface:Port"
                  and (.info.props["node.id"] as $id | $pv | index($id))
                  and .info.props["port.name"]=="monitor_FR") | .id) + [$cap]) as $srcs
    | .[] | select(.type=="PipeWire:Interface:Link"
                   and (.info["input-port-id"]==$fl or .info["input-port-id"]==$fr)
                   and (.info["output-port-id"] as $o | $srcs | index($o)))
    | .id' <<<"$dump")

if [[ -n $existing ]]; then
    for l in $existing; do pw-link -d "$l"; done
    notify "OFF"
    exit 0
fi

case $mode in
    direct)
        src=$capture_fr ;;
    pavu)
        # The Peak-detect node whose input_FR is fed by the mic's capture_FR;
        # take that node's monitor_FR.
        src=$(jq -r --argjson cap "$capture_fr" '
            (map(select(.type=="PipeWire:Interface:Link"
                        and .info["output-port-id"]==$cap) | .info["input-node-id"])) as $peers
            | (map(select(.type=="PipeWire:Interface:Node"
                          and .info.props["node.name"]=="PulseAudio Volume Control"
                          and (.id as $id | $peers | index($id))) | .id)) as $pv
            | .[] | select(.type=="PipeWire:Interface:Port"
                           and (.info.props["node.id"] as $id | $pv | index($id))
                           and .info.props["port.name"]=="monitor_FR") | .id' <<<"$dump" | head -n1)
        if [[ -z $src ]]; then
            notify "Peak-detect stream not found (open pavucontrol on the Input tab)"; exit 1
        fi ;;
    *) echo "usage: $0 [pavu|direct]"; exit 2 ;;
esac

pw-link "$src" "$play_fl"
pw-link "$src" "$play_fr"
notify "ON ($mode): mic FR → both ears"
