# modules/nixos/virt.nix
# Virtualisation — libvirt + virt-manager daemon.
# virt-manager GUI is installed via home/desktop-apps.nix.
# The libvirtd group is assigned in nixos/users.nix.
_:

{
  flake.modules.nixos.virt =
    { lib, ... }:
    {
      virtualisation.libvirtd = {
        enable = true;
        # 26.05: virtualisation.libvirtd.qemu.ovmf was removed; OVMF UEFI firmware
        # images shipped with QEMU are now available by default.
      };
      virtualisation.spiceUSBRedirection.enable = true;

      # 2026-12: the libvirtd module unconditionally puts cloud-hypervisor on
      # virtchd's PATH, and cloud-hypervisor-53.1 is marked insecure
      # (GHSA-v7p5-939x-236r). We only use QEMU, so drop it rather than
      # permitting the insecure package. Remove once nixpkgs gates/fixes this.
      systemd.services.virtchd.path = lib.mkForce [ ];
    };
}
