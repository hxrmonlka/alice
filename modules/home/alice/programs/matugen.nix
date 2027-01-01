{inputs, ...}: {
  flake.custom.alice.matugen = {config, ...}: let
    obsidianVault = "${config.home.homeDirectory}/Documents";
  in {
    xdg.configFile."matugen/templates/starship.toml".source = ./misc/starship-matugen.toml;
    xdg.configFile."matugen/templates/millennium.css".source = ./misc/millennium-matugen.css;
    xdg.configFile."matugen/templates/nushell.nu".source = ./misc/nushell-matugen.nu;
    xdg.configFile."nushell/autoload/.keep".text = "";
    xdg.configFile."matugen/templates/fish.fish".source = ./misc/fish-matugen.fish;
    xdg.configFile."fish/conf.d/.keep".text = "";
    xdg.configFile."matugen/templates/obsidian-material3.css".source = inputs.lumina + "/cli/resources/obsidian-material3.css";

    xdg.configFile."matugen/config.toml".text = ''
      [config]

      [templates]

      [templates.starship]
      input_path = '${config.xdg.configHome}/matugen/templates/starship.toml'
      output_path = '${config.home.homeDirectory}/.config/starship.toml'

      [templates.nushell]
      input_path = '${config.xdg.configHome}/matugen/templates/nushell.nu'
      output_path = '${config.xdg.configHome}/nushell/autoload/matugen-theme.nu'

      [templates.fish]
      input_path = '${config.xdg.configHome}/matugen/templates/fish.fish'
      output_path = '${config.xdg.configHome}/fish/conf.d/matugen-theme.fish'

      [templates.millennium]
      input_path = '${config.xdg.configHome}/matugen/templates/millennium.css'
      output_path = '${config.home.homeDirectory}/.steam/steam/millennium/themes/Material-Theme/css/main/colors/matugen.css'

      [templates.Obsidian]
      input_path = '${config.xdg.configHome}/matugen/templates/obsidian-material3.css'
      output_path = '${obsidianVault}/.obsidian/snippets/obsidian-material3.css'

       [templates.Obsidian-second]
       input_path = '${config.xdg.configHome}/matugen/templates/obsidian-material3.css'
       output_path = '${config.home.homeDirectory}/.alice/.obsidian/snippets/obsidian-material3.css'
    '';

    home.file.".steam/steam/millennium/themes/Material-Theme/js/main/colors/matugen.js" = {
      source = ./misc/millennium-matugen.js;
      force = true;
    };
  };
}
