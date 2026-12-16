{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  makeWrapper,
  libredirect,
  cups,
  glib,
  libxml2,
}:
# Canon UFR II LT printer driver (laser printers such as the LBP6230 that
# speak neither IPP nor PCL). Repacked from Canon's Debian package: the
# binaries are prebuilt, and nixpkgs' canon-cups-ufr2 is the other driver
# line, without these models.
let
  libPath = lib.makeLibraryPath [ cups glib libxml2 stdenv.cc.cc ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "canon-ufr2-lt";
  version = "5.10";

  src = fetchurl {
    url = "https://gdlp01.c-wss.com/gds/0/0100005950/11/linux-UFRIILT-drv-v510-m17n.tar.gz";
    hash = "sha256-GZ/w3RLHXV9SHCfCXXKeJg0l+PyqmMGqeuEanZidaXY=";
  };

  nativeBuildInputs = [ dpkg autoPatchelfHook makeWrapper ];
  buildInputs = [ (lib.getLib cups) glib stdenv.cc.cc ];
  # libcanonncapr.so loads libxml2 with dlopen; no DT_NEEDED entry points at it.
  runtimeDependencies = [ libxml2 ];

  unpackPhase = ''
    runHook preUnpack
    tar -xzf $src
    # pksmncapr is setuid in the package; the store allows no setuid bit.
    mkdir root
    dpkg-deb --fsys-tarfile linux-UFRIILT-drv-v${lib.replaceStrings [ "." ] [ "" ] finalAttrs.version}-m17n/x64/Debian/cnrdrvcups-ufr2lt-uk_${finalAttrs.version}-1.00_amd64.deb \
      | tar -x --no-same-owner --no-same-permissions -C root
    runHook postUnpack
  '';

  # The GTK tools (printer settings dialog, setup utility, status monitor)
  # are not needed for printing and would pull in GTK; the udev rule only
  # serves the status monitor over USB.
  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -a root/usr/{bin,lib,share} $out/
    rm $out/bin/{cngplp2l,cnsetuputil2l,ncapstatusui2l}
    rm -r $out/share/{applications,cngplp2l,cnsetuputil2l,doc,icons}
    # The PPDs name the driver's library directory; cnpkmodulencapr dlopens
    # from it, and libredirect does not reach the dynamic loader.
    substituteInPlace $out/share/cups/model/*.ppd \
      --replace-quiet '"/usr/lib/Canon/' "\"$out/lib/Canon/" \
      --replace-quiet '"/usr/share/ncapfilterr/' "\"$out/share/ncapfilterr/"
    runHook postInstall
  '';

  # The filter and its helpers exec each other and dlopen libraries under
  # fixed /usr paths; libredirect maps them into the store. Each executable
  # gets its own wrapper: libcanonncapr starts cnpkmodulencapr with a fresh
  # environment, so variables set only on the filter do not reach it.
  postFixup = ''
    for prog in $out/lib/cups/filter/rastertosfp $out/bin/* \
        $out/lib/Canon/CUPS_SFPR/Bins/* $out/lib/Canon/CUPS_SFPR/Utilities/pksmncapr; do
      wrapProgram "$prog" \
        --prefix LD_LIBRARY_PATH : "$out/lib:${libPath}" \
        --set LD_PRELOAD "${libredirect}/lib/libredirect.so" \
        --set NIX_REDIRECTS "/usr/bin=$out/bin:/usr/lib/Canon=$out/lib/Canon:/usr/share/caepcm=$out/share/caepcm:/usr/share/ncapfilterr=$out/share/ncapfilterr"
    done
  '';

  meta = {
    description = "Canon UFR II LT CUPS driver (LBP6030, LBP6230, LBP112, LBP113, LBP151, LBP7110C, LBP8100)";
    homepage = "https://sg.canon/en/support/0100595001";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
  };
})
