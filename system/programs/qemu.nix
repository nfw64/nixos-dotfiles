{
  config,
  pkgs,
  ...
}: let
  # Update these values matching your lspci output
  gpuPciAddr = "0000:01:00.0";
  gpuAudioPciAddr = "0000:01:00.1"; # Omit if your GPU doesn't have a separate audio function
  gpuVendorDevice = "10de:25a2";
  gpuAudioVendorDevice = "10de:2291";

  vmName = "win10";
in {
  # Enable Virtualization services
  virtualisation.libvirtd = {
    enable = true;
    qemu = {
      package = pkgs.qemu_kvm;
      runAsRoot = true;
      ovmf = {
        enable = true;
        packages = [pkgs.OVMFFull.fd];
      };
    };
  };

  # Make virt-manager available for simple GUI management
  programs.virt-manager.enable = true;

  # Libvirt QEMU Hook Script for Dynamic Unbind / Rebind
  environment.etc."libvirt/hooks/qemu".source = pkgs.writeShellScript "qemu-hook" ''
    GUEST_NAME="$1"
    OPERATION="$2"
    SUB_OPERATION="$3"

    if [ "$GUEST_NAME" = "${vmName}" ]; then
      if [ "$OPERATION" = "prepare" ] && [ "$SUB_OPERATION" = "begin" ]; then
        # --- PREPARE PHASE: UNBIND NVIDIA & ATTACH VFIO ---

        # 1. Kill any process that might be accessing /dev/dri/renderD*
        fuser -k /dev/dri/renderD128 || true
        fuser -k /dev/nvidia* || true

        # 2. Unbind GPU from Nvidia drivers
        echo "${gpuPciAddr}" > /sys/bus/pci/drivers/nvidia/unbind || true
        echo "${gpuAudioPciAddr}" > /sys/bus/pci/drivers/snd_hda_intel/unbind || true

        # 3. Register device IDs with vfio-pci and bind
        echo "${gpuVendorDevice}" > /sys/bus/pci/drivers/vfio-pci/new_id || true
        echo "${gpuAudioVendorDevice}" > /sys/bus/pci/drivers/vfio-pci/new_id || true
        echo "${gpuPciAddr}" > /sys/bus/pci/drivers/vfio-pci/bind || true
      fi

      if [ "$OPERATION" = "release" ] && [ "$SUB_OPERATION" = "end" ]; then
        # --- RELEASE PHASE: UNBIND VFIO & RESTORE NVIDIA ---

        # 1. Unbind from vfio-pci
        echo "${gpuPciAddr}" > /sys/bus/pci/drivers/vfio-pci/unbind || true
        echo "${gpuAudioPciAddr}" > /sys/bus/pci/drivers/vfio-pci/unbind || true

        # 2. Re-bind to Nvidia / Sound drivers
        echo "${gpuPciAddr}" > /sys/bus/pci/drivers/nvidia/bind || true
        echo "${gpuAudioPciAddr}" > /sys/bus/pci/drivers/snd_hda_intel/bind || true
      fi
    fi
  '';
}
