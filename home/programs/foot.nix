{ pkgs, ... }:

{
  home.packages = [
    pkgs.foot
  ];

  xdg.configFile."foot/foot.ini".text = ''
    [main]
    font=Libertinus Mono:size=10
    pad=7x7
    include=~/.config/foot/themes/matugen.ini

    [cursor]
    blink=no
    blink-rate=500

    [bell]
    urgent=no

    [csd]
    preferred=none
    border-width=0

    [key-bindings]
    clipboard-copy=Control+Shift+c
    clipboard-paste=Control+Shift+v

    scrollback-up-line=Control+Shift+Up
    scrollback-down-line=Control+Shift+Down
    scrollback-up-page=Control+Shift+Page_Up
    scrollback-down-page=Control+Shift+Page_Down
  '';
}
