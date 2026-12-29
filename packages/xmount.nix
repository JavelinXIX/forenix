{ pkgs }:

# The pinned Nixpkgs has no xmount and no FUSE 2. Use the current FUSE 3
# compatible Debian-repacked upstream source, rather than bundling FUSE 2.
pkgs.stdenv.mkDerivation {
  pname = "xmount";
  version = "1.3.1";
  src = pkgs.fetchurl {
    url = "https://deb.debian.org/debian/pool/main/x/xmount/xmount_1.3.1+ds.orig.tar.xz";
    sha256 = "466591818c2f4aab86b4ce08ea736fb6f502dd1243310f2f953b5cf6996f40c2";
  };
  nativeBuildInputs = [ pkgs.cmake pkgs.pkg-config ];
  buildInputs = with pkgs; [ fuse3 libewf libbfio afflib gnutls zlib ];
  cmakeFlags = [ "-DCMAKE_BUILD_TYPE=Release" ];

  meta = {
    description = "Cross-mount raw and forensic image formats using FUSE 3";
    homepage = "https://www.sits.lu/xmount";
    license = pkgs.lib.licenses.gpl3Plus;
    platforms = pkgs.lib.platforms.linux;
    mainProgram = "xmount";
  };
}
