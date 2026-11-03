{ ... }:

{
  dotfiles = {
    hostname = "thinkpad-t490";
    monitors = {
      devices = {
        mon1 = {
          mode = "1920x1080@60Hz";
          name = "LG Display 0x05FA Unknown";
        };
        mon2 = {
          mode = "1920x1080@144Hz";
          name = "Dell Inc. S2419HGF 6KFK7P2";
        };
      };
      profiles = {
        undocked = [
          {
            monitor = "mon1";
            workspaces = [ "1" "2" "3" "4" "5" "6" "7" "8" ];
          }
        ];
        docked = [
          {
            monitor = "mon2";
            position = "0,0";
            workspaces = [ "1" "2" "3" "4" ];
          }
          {
            monitor = "mon1";
            position = "0,1080";
            workspaces = [ "5" "6" "7" "8" ];
          }
        ];
      };
    };
  };
}
