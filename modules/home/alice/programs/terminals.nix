{
  self,
  inputs,
  ...
}: {
  flake.custom.alice.terminals = {
    pkgs,
    lib,
    ...
  }: {
    programs.kitty = {
      enable = true;
      enableGitIntegration = true;
      font = {
        name = "JetBrainsMono Nerd Font";
        size = 11.0;
      };
      settings = {
        "cursor_shape" = "beam";
        confirm_os_window_close = 0;
        shell = lib.getExe pkgs.nushell;
        cursor_trail = 1;
        background_opacity = 0.81;
      };
      keybindings = {
        "ctrl+c" = "copy_or_interrupt";
        "ctrl+shift+h" = "previous_tab";
        "ctrl+shift+l" = "next_tab";
      };
      extraConfig = ''
        include shoji-theme.conf
      '';
    };

    xdg.desktopEntries = {
      kitty = {
        name = "kitty";
        exec = lib.getExe pkgs.kitty;
        noDisplay = true;
      };
      kitty-fish = {
        name = "Kitty (Fish)";
        genericName = "Terminal emulator";
        comment = "Fast, feature-rich, GPU based terminal";
        exec = "${lib.getExe pkgs.kitty} --override shell=${lib.getExe pkgs.fish}";
        icon = "kitty";
        terminal = false;
        categories = ["System" "TerminalEmulator"];
      };
      kitty-nushell = {
        name = "Kitty (Nushell)";
        genericName = "Terminal emulator";
        comment = "Fast, feature-rich, GPU based terminal";
        exec = "${lib.getExe pkgs.kitty} --override shell=${lib.getExe pkgs.nushell}";
        icon = "kitty";
        terminal = false;
        categories = ["System" "TerminalEmulator"];
      };
    };
  };
}
