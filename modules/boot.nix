{ config, pkgs, lib, ... }:

with lib;

{
  options.dotfiles = {
    silentBoot.enable = mkOption {
      type = types.bool;
      default = true;
      description = "Enable silent boot.";
    };
  };
  config = mkMerge [

    {
      boot.loader = {
        efi.canTouchEfiVariables = true;
        systemd-boot = {
          enable = true;
          editor = false;
        };
      };
    }

    (mkIf config.dotfiles.silentBoot.enable {
      boot = {
        loader.timeout = 0;
        consoleLogLevel = 0;
        kernelParams = [
          "quiet"
          "vt.global_cursor_default=0"
        ];
        plymouth = let 
          fontName = config.dotfiles.font;
          fontPackage = config.dotfiles.fontPackage;
        in rec {
          enable = true;
          theme = "minimal";
          font = let 
            family = replaceStrings [ " " ] [ "" ] fontName;
            dir = removeSuffix "NerdFont" family;
          in "${fontPackage}/share/fonts/truetype/NerdFonts/${dir}/${family}Mono-Text.ttf";
          themePackages = let 
            script = pkgs.writeText "${theme}.script" ''
              Window.SetBackgroundTopColor(0, 0, 0);
              Window.SetBackgroundBottomColor(0, 0, 0);

              global.gap = 6;
              global.font = "${fontName} Mono Text 24";
              global.cx = Window.GetWidth() / 2;
              global.count = -1;
              global.tick = 0;
              global.active = 0;

              star.image = Image.Text("*", 1, 1, 1, 1, global.font);
              global.step = star.image.GetWidth() + global.gap;

              cursor.image = Image.Text("|", 1, 1, 1, 1, global.font);
              cursor.sprite = Sprite(cursor.image);
              cursor.sprite.SetOpacity(0);
              global.cw = cursor.image.GetWidth();
              global.y = Window.GetHeight() / 2 - cursor.image.GetHeight() / 2;

              fun hide_stars(from) {
                for (i = from; global.stars[i]; i++) global.stars[i].SetOpacity(0);
              }

              fun layout(n) {
                w = 0;
                if (n > 0) w = n * global.step;
                x = global.cx - (w + global.cw) / 2;
                for (i = 0; i < n; i++) {
                  if (!global.stars[i]) global.stars[i] = Sprite(star.image);
                  global.stars[i].SetPosition(x + i * global.step, global.y, 1);
                  global.stars[i].SetOpacity(1);
                }
                hide_stars(n);
                cursor.sprite.SetPosition(x + w, global.y, 1);
              }

              fun on_password(prompt, bullets) {
                if (global.active && bullets == global.count) return;
                global.active = 1;
                global.count = bullets;
                global.tick = 0;
                cursor.sprite.SetOpacity(1);
                layout(bullets);
              }

              fun on_normal() {
                global.active = 0;
                global.count = -1;
                hide_stars(0);
                cursor.sprite.SetOpacity(0);
              }

              fun on_refresh() {
                if (!global.active) return;
                global.tick = global.tick + 1;
                if (global.tick == 25) cursor.sprite.SetOpacity(0);
                else if (global.tick >= 50) {
                  global.tick = 0;
                  cursor.sprite.SetOpacity(1);
                }
              }

              Plymouth.SetDisplayPasswordFunction(on_password);
              Plymouth.SetDisplayNormalFunction(on_normal);
              Plymouth.SetRefreshFunction(on_refresh);
            '';
          in [
            (pkgs.runCommand "plymouth-theme-${theme}" { } ''
              dir=$out/share/plymouth/themes/${theme}
              mkdir -p $dir
              cp ${script} $dir/${theme}.script
              cat > $dir/${theme}.plymouth <<EOF2
              [Plymouth Theme]
              Name=${theme}
              Description=${theme}
              ModuleName=script

              [script]
              ImageDir=$dir
              ScriptFile=$dir/${theme}.script
              EOF2
            '')
          ];
        };
      };
    })
  ];
}
