{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [ android-tools usbutils ];

  services.udev.extraRules = ''
    # Unisoc/Spreadtrum flash mode (spd_dump / ResearchDownload)
    SUBSYSTEM=="usb", ATTR{idVendor}=="1782", ATTR{idProduct}=="4d00", MODE="0666", TAG+="uaccess"
    # MediaTek BROM/preloader (mtkclient), only used if the phone turns out to be MediaTek
    SUBSYSTEM=="usb", ATTR{idVendor}=="0e8d", MODE="0666", TAG+="uaccess"
  '';
}
