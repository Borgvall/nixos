{
  config,
  lib,
  pkgs,
  ...
}:

let
  mailcommand =
    if config.programs.evolution.enable then "evolution"
    else if config.programs.thunderbird.enable then "thunderbird"
    else "firefox -P ms365"; # Firefox profile for Outlook&Co
in
lib.mkIf config.hostSpecifics.extraFeatures.sway {
  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
    extraPackages = with pkgs; [
      swayidle
      swaylock
      swaynotificationcenter
      wofi
      wofi-emoji
      alacritty
      conky
      polkit_gnome
    ];
  };

  fonts.packages = [ pkgs.source-code-pro ];

  xdg.portal.wlr.enable = true;

  # Enable Vulkan-renderer, allows one to enable HDR
  environment.sessionVariables = lib.optionalAttrs config.hostSpecifics.preferVulkan {
    WLR_RENDERER = "vulkan";
  };

  environment.etc."conky/conky-sway.conf".text =
    let
      inherit (config.hostSpecifics.interfaceNames) wlan eth;
      ifaceSpeed =
        desc: iface:
        if (null == iface) then null else "${desc} \${downspeed ${iface}} down \${upspeed ${iface}} up";
      conkies = lib.remove null [
        "CPU \${cpu cpu0}%"
        "RAM \${mem}"
        "SWAP \${swap}"
        (ifaceSpeed "WLAN" wlan)
        (ifaceSpeed "NET" eth)
        "\${time %a %d %b %R}"
      ];
      conkieText = lib.strings.concatStringsSep " | " conkies;
    in
    ''
      conky.config = {
        output_backend = 'console'
      }

      conky.text = [[
        ${conkieText}
      ]]
    '';

  environment.etc."xdg/alacritty/alacritty.toml".text = ''
    [window]
    opacity = 0.9
  '';

  environment.etc."sway/config".text =
    let
      xkb = config.services.xserver.xkb;
    in ''
    # sway config file (v4)

    # Load NixOS sway settings
    include /etc/sway/config.d/*.conf

    set $mod Mod4

    input "type:keyboard" {
      xkb_layout "${xkb.layout}"
      xkb_variant "${xkb.variant}"
      xkb_options ${xkb.options}
    }

    output * {
      background #c9ecee solid_color
      dpms on
    }

    # Physically the BenQ stands to the left of the LG panel, which is the
    # opposite of sway's default left-to-right order. Positions are absolute,
    # so the LG starts at the BenQ's 1920 px width.
    output "BNQ BenQ GL2450 41H09227019" {
      position 0 0
    }

    output "BNQ BenQ GL2450 C2F02109019" {
      position 1920 0
    }

    output "LG Display 0x02DC Unknown" {
      position 1920 0
    }

    output "Hewlett Packard HP 27es 3CM9271PKW   " {
      #max_render_time 2
    }

    output "Samsung Electric Company SAMSUNG 0x00000F00" {
      adaptive_sync on
      #max_render_time 2
      #scale 1.2
    }

    output "Unknown Unknown Unknown" {
      mode 1600x1200
    }

    output "Red Hat, Inc. QEMU Monitor Unknown" {
      mode 1600x1200
    }

    # Move the cursor to the middle of a window when focus changes,
    # matching Hyprland's default cursor behaviour.
    mouse_warping container

    # Hide the cursor again as soon as a key is pressed, so it does not
    # linger in the middle of the newly focused window. Moving the mouse
    # makes it reappear.
    seat * hide_cursor when-typing enable

    font pango:Source Code Pro Regular 11

    workspace_layout default

    # Small screens: keep title bars, but draw no window border
    ${lib.optionalString config.hostSpecifics.smallMonitor ''
      default_border normal 0
    ''}

    # Use Mouse+$mod to drag floating windows to their wanted position
    floating_modifier $mod

    # start a terminal
    bindsym $mod+Return exec alacritty

    # kill focused window
    bindsym $mod+v kill

    # start wofi (a program launcher)
    bindsym $mod+e exec wofi -S run
    bindsym $mod+p exec wofi -S drun

    #start wofi-emoji to enter Unicode-emojis
    bindsym $mod+colon exec wofi-emoji

    # change focus
    bindsym $mod+n focus left
    bindsym $mod+t focus down
    bindsym $mod+r focus up
    bindsym $mod+d focus right

    # move focused window
    bindsym $mod+h move left
    bindsym $mod+f move down
    bindsym $mod+g move up
    bindsym $mod+q move right

    # alternatively, you can use the cursor keys:
    bindsym $mod+Left move left
    bindsym $mod+Down move down
    bindsym $mod+Up move up
    bindsym $mod+Right move right

    # enter fullscreen mode for the focused container
    bindsym $mod+l fullscreen

    # change container layout (stacked, tabbed, toggle split)
    bindsym $mod+u layout stacking
    bindsym $mod+i layout tabbed
    bindsym $mod+a layout toggle split

    # toggle tiling / floating
    bindsym $mod+Shift+space floating toggle

    # change focus between tiling / floating windows
    bindsym $mod+space focus mode_toggle

    # focus the parent container
    bindsym $mod+m focus parent

    # focus the child container
    bindsym $mod+Shift+m focus child

    bindsym $mod+period workspace next_on_output
    bindsym $mod+comma workspace prev_on_output
    bindsym $mod+1 workspace 1
    bindsym $mod+2 workspace 2
    bindsym $mod+3 workspace 3
    bindsym $mod+4 workspace 4
    bindsym $mod+5 workspace 5
    bindsym $mod+6 workspace 6
    bindsym $mod+7 workspace 7
    bindsym $mod+8 workspace 8
    bindsym $mod+9 workspace 9
    bindsym $mod+0 workspace 10
    bindsym $mod+KP_1 workspace 1
    bindsym $mod+KP_2 workspace 2
    bindsym $mod+KP_3 workspace 3
    bindsym $mod+KP_4 workspace 4
    bindsym $mod+KP_5 workspace 5
    bindsym $mod+KP_6 workspace 6
    bindsym $mod+KP_7 workspace 7
    bindsym $mod+KP_8 workspace 8
    bindsym $mod+KP_9 workspace 9
    bindsym $mod+KP_0 workspace 10

    bindsym $mod+Shift+period move container to workspace next_on_output
    bindsym $mod+Shift+comma move container to workspace prev_on_output
    bindsym $mod+Shift+1 move container to workspace 1
    bindsym $mod+Shift+2 move container to workspace 2
    bindsym $mod+Shift+3 move container to workspace 3
    bindsym $mod+Shift+4 move container to workspace 4
    bindsym $mod+Shift+5 move container to workspace 5
    bindsym $mod+Shift+6 move container to workspace 6
    bindsym $mod+Shift+7 move container to workspace 7
    bindsym $mod+Shift+8 move container to workspace 8
    bindsym $mod+Shift+9 move container to workspace 9
    bindsym $mod+Shift+0 move container to workspace 10
    bindsym $mod+Shift+KP_1 move container to workspace 1
    bindsym $mod+Shift+KP_2 move container to workspace 2
    bindsym $mod+Shift+KP_3 move container to workspace 3
    bindsym $mod+Shift+KP_4 move container to workspace 4
    bindsym $mod+Shift+KP_5 move container to workspace 5
    bindsym $mod+Shift+KP_6 move container to workspace 6
    bindsym $mod+Shift+KP_7 move container to workspace 7
    bindsym $mod+Shift+KP_8 move container to workspace 8
    bindsym $mod+Shift+KP_9 move container to workspace 9
    bindsym $mod+Shift+KP_0 move container to workspace 10

    # reload the configuration file
    bindsym $mod+y reload
    # start sway inplace (preserves your layout/session, can be used to upgrade sway)
    bindsym $mod+Shift+y restart
    # exit sway (logs you out of your X session)
    bindsym $mod+x exec swaynag -t warning -m 'Do you really want to exit sway?'\
      -B 'Logout' 'swaymsg exit'\
      -B 'Suspend' 'systemctl suspend'\
      -B 'Poweroff' 'systemctl poweroff'\
      -B 'Reboot' 'systemctl reboot'
    bindsym $mod+Shift+x exit

    # lock the screen
    bindsym $mod+Pause exec swaylock

    # Toggle the internal laptop screen
    bindsym $mod+Home output 'LVDS-1' toggle

    # resize window (you can also use the mouse for that)
    mode "resize" {
            # These bindings trigger as soon as you enter the resize mode

            # Pressing left will shrink the window’s width.
            # Pressing right will grow the window’s width.
            # Pressing up will shrink the window’s height.
            # Pressing down will grow the window’s height.
            bindsym d resize shrink width 10 px or 10 ppt
            bindsym r resize grow height 10 px or 10 ppt
            bindsym t resize shrink height 10 px or 10 ppt
            bindsym n resize grow width 10 px or 10 ppt

            # same bindings, but for the arrow keys
            bindsym Left resize shrink width 10 px or 10 ppt
            bindsym Down resize grow height 10 px or 10 ppt
            bindsym Up resize shrink height 10 px or 10 ppt
            bindsym Right resize grow width 10 px or 10 ppt

            # back to normal: Enter or Escape
            bindsym Return mode "default"
            bindsym Escape mode "default"
    }
    bindsym $mod+c mode "resize"

    mode "Start Programme" {
      bindsym f exec firefox
      bindsym d exec nautilus
      bindsym m exec ${mailcommand}
      bindsym v exec gvim
      bindsym p exec seahorse
      bindsym s exec steam
      bindsym h exec heroic
      bindsym w exec wire-desktop --password-store=gnome-libsecret

      # back to normal: Enter or Escape
      bindsym Return mode "default"
      bindsym Escape mode "default"
    }
    bindsym $mod+s mode "Start Programme"

    # start an environment for setting configuration
    mode "Einstellungen" {
      # Wechsel zwischen PAL und NTSC
      bindsym p output * mode 3840x2160@50Hz
      bindsym n output * mode 3840x2160@60Hz

      bindsym v output * adaptive_sync off
      bindsym Shift+v output * adaptive_sync on
      bindsym h output * hdr off
      bindsym Shift+h output * hdr on

      # Wechsel zwischen NEO und Nodeadkeys
      bindsym e input * xkb_switch_layout 1
      bindsym f input * xkb_switch_layout 0

      # back to normal: Enter or Escape
      bindsym Return mode "default"
      bindsym Escape mode "default"
    }
    bindsym $mod+w mode "Einstellungen"

    # toggle if the bar is hidden or shown
    bindsym $mod+j bar mode toggle

    # Start i3bar to display a workspace bar (plus the system information i3status
    # finds out, if available)
    bar {
      status_command conky --config=/etc/conky/conky-sway.conf
      ${lib.optionalString config.hostSpecifics.smallMonitor "mode hide"}
      modifier $mod
      position top
    }

    #startup programs at the beginning
    exec ${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1
    exec dbus-update-activation-environment --systemd --all

    # Sway notification center
    exec swaync
    # Toggle control center
    bindsym $mod+dead_circumflex exec swaync-client -t -sw

    # Lock screen before suspend
    exec swayidle -w \
      before-sleep 'swaylock -f'

    # See "window_properties" of `swaymsg -t get_tree`
    for_window [title="^EA$"] floating enable
    for_window [app_id="zoom"] floating enable
    for_window [title="^Ubisoft Connect$"] floating enable
  '';
}
