#!/usr/bin/env bash
set -e

# Wrap text in a background with rounded ends: pill BACKGROUND TEXT
pill() {
    echo "#[fg=$1,bg=$status_bg]$pill_left#[fg=default,bg=$1]$2#[fg=$1,bg=$status_bg]$pill_right"
}

# A pill that is shown, with a space before it, only while a tmux format is
# true: pill_if FORMAT BACKGROUND TEXT
pill_if() {
    local text
    text=" $(pill "$2" "#[fg=colour16]$3")"
    # commas separate the branches of #{?...}, so those in the styles need a "#"
    echo "#{?$1,${text//,/#,},}"
}

apply_theme() {
    # panes
    pane_border_fg=colour8 # gray
    pane_active_border_fg=colour4 # blue

    tmux set -g pane-border-style fg=$pane_border_fg \; set -g pane-active-border-style fg=$pane_active_border_fg

    display_panes_active_colour=colour4 # blue
    display_panes_colour=colour4 # blue
    tmux set -g display-panes-active-colour $display_panes_active_colour \; set -g display-panes-colour $display_panes_colour

    # messages
    message_fg=colour16           # black
    message_bg=colour11 # yellow
    message_attr=bold
    tmux set -g message-style fg=$message_fg,bg=$message_bg,$message_attr

    message_command_fg=colour16   # black
    message_command_bg=colour160  # light yellow
    tmux set -g message-command-style fg=$message_command_fg,bg=$message_command_bg,$message_attr

    # windows mode
    mode_fg=colour16   # black
    mode_bg=colour11 # yellow
    mode_attr=bold
    tmux setw -g mode-style fg=$mode_fg,bg=$mode_bg,$mode_attr

    # status line
    status_fg=colour250 # light gray
    status_bg=colour0 # black
    tmux set -g status-style fg=$status_fg,bg=$status_bg

    # icons and rounded ends, from Nerd Fonts
    icon_session= # cod-terminal_tmux
    icon_zoomed=󰍉 # md-magnify
    icon_activity=● # plain Unicode circle
    icon_kube=󰠳 # md-ship_wheel (md-kubernetes is a blob at small sizes)
    icon_load=󰓅 # md-speedometer
    icon_date=󰃭 # md-calendar
    icon_time= # oct-clock (outlined: solid clocks are blobs at small sizes)
    pill_left= # ple-left_half_circle_thick
    pill_right= # ple-right_half_circle_thick

    session_fg=colour16 # black
    session_bg=colour11 # yellow
    status_left="$(pill $session_bg "#[fg=$session_fg]$icon_session #S") "
    tmux set -g status-left-length 32 \; set -g status-left "$status_left"

    window_status_fg=colour247 # gray
    window_status_index_fg=colour4 # blue
    window_status_activity_icon_fg=colour11 # yellow
    window_status_zoomed="#{?window_zoomed_flag, $icon_zoomed ,}"
    window_status_format=" #[fg=$window_status_index_fg]#I#[fg=default] #W$window_status_zoomed#{?window_activity_flag,#[fg=$window_status_activity_icon_fg] $icon_activity,} "
    tmux setw -g window-status-style fg=$window_status_fg,bg=$status_bg \; setw -g window-status-format "$window_status_format"

    window_status_current_fg=colour16 # black
    window_status_current_bg=colour12 # light blue
    window_status_current_format="$(pill $window_status_current_bg "#[fg=$window_status_current_fg]#I #W$window_status_zoomed")"
    tmux setw -g window-status-current-format "$window_status_current_format"
    tmux set -g status-justify left

    window_status_activity_fg=colour254 # white
    tmux setw -g window-status-activity-style fg=$window_status_activity_fg,bg=$status_bg

    window_status_bell_fg=colour11 # yellow
    window_status_bell_bg=colour16
    window_status_bell_attr=blink,bold
    tmux setw -g window-status-bell-style fg=$window_status_bell_fg,bg=$window_status_bell_bg,$window_status_bell_attr

    tmux setw -g window-status-last-style default

    # clock
    clock_mode_colour=colour4 # blue
    tmux setw -g clock-mode-colour $clock_mode_colour

    # Kubernetes context, with the namespace unless it is "default"
    kube_fg=colour254 # white
    kube="#(KUBE_TMUX_SYMBOL_ENABLE=false /bin/bash $HOME/.tmux/plugins/kube-tmux/kube.tmux $kube_fg $kube_fg $kube_fg | sed 's/:#.fg=$kube_fg.default//')"
    load="#(uptime | sed 's/.*averages*: *//; s/,//g')"

    pill_bg=colour236 # dark gray
    time_fg=colour16 # black
    time_bg=colour12 # light blue
    prefix_key="$(tmux show -gv prefix | tr '[:lower:]' '[:upper:]' | sed 's/C-/^/')"
    status_right="$(pill_if synchronize-panes colour13 Sync)"
    status_right="$status_right$(pill_if pane_in_mode colour10 Copy)"
    status_right="$status_right$(pill_if client_prefix colour4 "#[fg=colour231]$prefix_key")"
    status_right="$status_right $(pill $pill_bg "#[fg=colour12]$icon_kube $kube")"
    status_right="$status_right $(pill $pill_bg "#[fg=colour11]$icon_load #[fg=$status_fg]$load")"
    status_right="$status_right $(pill $pill_bg "#[fg=colour13]$icon_date #[fg=$status_fg]%a %d %b")"
    status_right="$status_right $(pill $time_bg "#[fg=$time_fg]$icon_time %R")"
    tmux set -g status-right-length 120 \; set -g status-right "$status_right"
}

apply_theme
