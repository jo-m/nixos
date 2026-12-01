# Generic boot and kernel options.
{
  pkgs,
  lib,
  ...
}: {
  # Kernel
  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.kernelParams = [
    "mitigations=off"
  ];

  zramSwap = {
    enable = true;
    algorithm = "zstd";
  };

  environment.systemPackages = [
    # For debugging and troubleshooting Secure Boot.
    pkgs.sbctl
  ];

  # The ESP is mounted world-readable by default (fmask/dmask=0022), which makes
  # bootctl complain that the boot random-seed file is world accessible. Keep
  # the ESP root-only instead; everything that writes to it runs as root.
  fileSystems."/boot".options = lib.mkForce ["fmask=0077" "dmask=0077"];

  # Bootloader and secure boot.
  # https://github.com/nix-community/lanzaboote/blob/v0.4.2/docs/QUICK_START.md
  boot.loader.systemd-boot.enable = lib.mkForce false;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl";
  };
}
