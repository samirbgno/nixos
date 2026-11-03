{ config, pkgs, lib, ... }:

with lib;

{
  options.dotfiles.programs = {
    qemu.enable = mkEnableOption "Enable QEMU.";
    docker.enable = mkEnableOption "Enable Docker.";
  };
  config = let 
    user = config.dotfiles.user;
  in mkMerge [

    # --- qemu --- #
    (mkIf config.dotfiles.programs.qemu.enable {
      virtualisation = {
        spiceUSBRedirection.enable = true;
        libvirtd = {
          enable = true;
          extraConfig = "timeout = 120";
          qemu = {
            runAsRoot = true;
            swtpm.enable = true;
            package = pkgs.qemu_kvm;
            vhostUserPackages = with pkgs; [ virtiofsd ];
          };
        };
      };
      environment.systemPackages = with pkgs; [
        spice-gtk
        virt-manager
      ];
      users.users.${user}.extraGroups = [ "libvirtd" ];
      systemd = {
        tmpfiles.settings."10-libvirt-nocow" = {
          "/var/lib/libvirt/images" = {
            h.argument = "+C";
            d = {
              mode = "0711";
              user = "root";
              group = "root";
            };
          };
        };
        services.libvirtd.wantedBy = lib.mkForce [ ];
        sockets = {
          virtlogd.wantedBy = [ "sockets.target" ];
          libvirtd.wantedBy = [ "sockets.target" ];
          virtlockd.wantedBy = [ "sockets.target" ];
        };
      };
    })

    # --- docker --- #
    (mkIf config.dotfiles.programs.docker.enable {
      virtualisation.docker = {
        enable = true;
        enableOnBoot = false;
        daemon.settings.shutdown-timeout = 15;
      };
      networking = {
        bridges.virbr0.interfaces = [ ];
        interfaces.virbr0.useDHCP = false;
      };
      users.users.${user}.extraGroups = [ "docker" ];
    })

  ];
}
