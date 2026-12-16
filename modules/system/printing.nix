{ pkgs, ... }:
# Network printers, found over mDNS. A printer that speaks IPP Everywhere
# needs no driver: CUPS builds the queue from the printer's own description.
# Add it in Plasma's System Settings > Printers, or with
#   lpadmin -p <name> -E -v ipp://<host>.local/ipp/print -m everywhere
#
# The Canon LBP6230dw at home has no IPP (only LPD, RAW and WSD) and speaks
# only Canon's UFR II LT, so it needs the vendor driver from
# pkgs/canon-ufr2-lt and a queue on raw port 9100:
#   lpadmin -p canon -E -v socket://<host>:9100 -m CNRCUPSLBP6230ZNK.ppd
{
  services.printing = {
    enable = true;
    drivers = [ (pkgs.callPackage ../../pkgs/canon-ufr2-lt/package.nix { }) ];
  };

  # mDNS discovery of printers (and other .local hosts). openFirewall opens
  # UDP 5353 for the replies.
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };
}
