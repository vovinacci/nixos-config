{ ... }:
# Network printers, found over mDNS and driven driverless (IPP Everywhere),
# for example the Canon LBP6230dw at home. No vendor driver is installed:
# CUPS builds the queue from the printer's own description. Add the printer
# in Plasma's System Settings > Printers, or with
#   lpadmin -p canon -E -v ipp://<host>.local/ipp/print -m everywhere
{
  services.printing.enable = true;

  # mDNS discovery of printers (and other .local hosts). openFirewall opens
  # UDP 5353 for the replies.
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };
}
