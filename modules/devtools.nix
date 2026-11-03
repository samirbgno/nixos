{ config, pkgs, lib, ... }:

with lib;

let
  user = config.dotfiles.user;
  langs = config.dotfiles.dev.languages;
in {
  options.dotfiles.dev = {
    claude-code.enable = mkEnableOption "Enable Claude Code.";
    languages = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = "List of programming languages to install.";
    };
  };

  config = mkMerge [

    # --- git --- #
    {
      home-manager.users.${user}.programs = {
        git = {
          enable = true;
          settings = {
            user = {
              name = "samir";
              email = "samirbgno@gmail.com";
            };
            pull.rebase = true;
            fetch.prune = true;
            core.autocrlf = "input";
            rebase.autoStash = true;
            init.defaultBranch = "main";
          };
        };
        gh = {
          enable = true;
          settings.git_protocol = "ssh";
        }; 
      };
    }

    # --- direnv --- #
    {
      home-manager.users.${user}.programs.direnv = {
        enable = true;
        silent = true;
        nix-direnv.enable = true;
        config = {
          whitelist = {
            prefix = [
              "/home/${user}/repos"
            ];
          };
        };
      };
    }

    # --- ssh --- #
    {
      home-manager.users.${user} = {
        services.ssh-agent.enable = true;
        programs.ssh = {
          enable = true;
          enableDefaultConfig = false;
          settings = {
            "*".AddKeysToAgent = "yes";
            workstation = {
              User = user;
              HostName = "192.168.100.13";
            };
          };
        };
      };
    }
 
    # --- languages --- #
    (mkIf (elem "nix" langs){
      boot.binfmt.emulatedSystems = [ "aarch64-linux" ];
      home-manager.users.${user}.home.packages = with pkgs; [
        nixd
        nixfmt
        statix
        deadnix
        waypipe
        nix-update
        nixpkgs-vet
        nixpkgs-review
      ];
    })
    {
      home-manager.users.${user}.home.packages = with pkgs; [ ]
        ++ optionals (elem "latex" langs) [
          texliveFull
        ]
        ++ optionals (elem "c" langs) [
          gcc
          gnumake
        ]
        ++ optionals (elem "python" langs) [
          python3
        ];
    }

    # --- claude-code --- #
    (mkIf config.dotfiles.dev.claude-code.enable {
      home-manager.users.${user}.programs.claude-code = {
        enable = true;
      };
    })

    # --- sdx --- #
    {
      home-manager.users.${user}.home.packages = with pkgs; [
        openspec
        insomnia
        android-tools
      ];
    }

  ];
}
