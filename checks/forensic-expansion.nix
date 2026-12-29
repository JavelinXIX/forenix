{ pkgs, tools }:
pkgs.runCommand "forenix-expanded-tools" {
  nativeBuildInputs = [ pkgs.binutils ];
} ''
  export HOME="$TMPDIR/home"
  mkdir -p "$HOME"
  ${tools.memprocfs}/bin/memprocfs-python -c 'import memprocfs; assert memprocfs.Vmm'
  readelf -d ${tools.memprocfs}/libexec/memprocfs/memprocfs > memprocfs-elf.txt
  grep -F libfuse3 memprocfs-elf.txt
  ! grep -F libfuse.so.2 memprocfs-elf.txt
  # Help/no-argument invocation may return nonzero in upstream MemProcFS.
  ${tools.memprocfs}/bin/memprocfs > memprocfs-help.txt 2>&1 || true
  grep -i memprocfs memprocfs-help.txt
  ${tools.yarp}/bin/yarp-python -c 'from yarp import Registry, RegistryRecover, RegistryCarve'
  for command in yarp-print yarp-timeline yarp-carver yarp-memcarver; do
    ${tools.yarp}/bin/"$command" --help
  done
  ${tools.bmc-tools}/bin/bmc-tools --help
  ${tools.evtxtract}/bin/evtxtract --help
  ${tools.libvshadow-vss-carver}/bin/vshadowmount-vss-carver -h > vshadow-help.txt 2>&1
  grep -F 'catalog' vshadow-help.txt
  grep -F 'store' vshadow-help.txt
  ${tools.libvshadow-vss-carver}/bin/vshadowinfo-vss-carver -h
  ${tools.python-cim}/bin/cim-python -c 'from cim import CIM; from cim.objects import Namespace'
  ${tools.python-cim}/bin/cim-timeline --help
  ${tools.libesedb}/bin/esedbinfo -h
  ${tools.libesedb}/bin/esedbexport -h
  ${tools.libbde}/bin/bdeinfo -h
  test -x ${tools.libbde}/bin/bdemount
  test -x ${tools.testdisk}/bin/testdisk
  test -x ${tools.testdisk}/bin/photorec
  ${tools.wireshark}/bin/tshark --version
  test -x ${tools.wireshark}/bin/wireshark
  printf 'FORENIX_MARKER analyst@example.com\n' > feature.txt
  sha256sum feature.txt > fixture.sha256
  ${tools.ripgrep}/bin/rg FORENIX_MARKER feature.txt
  ${tools.hashdeep}/bin/hashdeep -c sha256 feature.txt > hashes.txt
  grep -F "$(sha256sum feature.txt | cut -d ' ' -f 1)" hashes.txt
  ${tools.sqlite}/bin/sqlite3 :memory: 'SELECT 42;' | grep -x 42
  ${tools.bulk-extractor}/bin/bulk_extractor -o features feature.txt
  grep -F analyst@example.com features/email.txt
  sha256sum -c fixture.sha256
  touch "$out"
''
