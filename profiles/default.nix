{ pkgs, tools, trivium-cli, tshark }:

let
  artwork = pkgs.runCommand "forenix-artwork" { } ''
    install -Dm644 ${../assets/wallpaper.png} "$out/share/forenix/wallpaper.png"
    install -Dm644 ${../assets/logo.png} "$out/share/forenix/logo.png"
  '';
  common = builtins.attrValues (removeAttrs tools [
    "wireshark" "vscode" "imhex" "trivium"
  ]);
  links = [ "/bin" "/sbin" "/share/forenix" ];
  full = pkgs.buildEnv {
    name = "forenix-full";
    paths = common ++ [ tools.wireshark tools.vscode tools.imhex tools.trivium artwork ];
    pathsToLink = links ++ [ "/share/applications" "/share/icons" "/share/pixmaps" ];
  };
  cli = pkgs.buildEnv {
    name = "forenix-cli";
    paths = common ++ [ tshark trivium-cli ];
    pathsToLink = links;
  };
in
{
  inherit full cli;
  default = full;
}
