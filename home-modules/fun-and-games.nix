{ config, lib, pkgs, ... }:

let
  # The three Bungie Marathon trilogy games originally installed as x86_64
  # Flatpaks (org.bungie.source.Marathon{,2,Infinity}) plus every other
  # scenario package nixpkgs ships for the Aleph One engine
  # (alephone-*). The engine (pkgs.alephone) is native aarch64, unlike
  # the Flatpaks, so these run without emulation.
  #
  # Upstream scenario packages all provide a binary called
  # `alephone` (a wrapper adding that scenario's data dir), so
  # installing them via home.packages clashes on bin/alephone.
  # Instead we install the engine once and create one uniquely-named
  # wrapper per scenario.
  #
  # Pin to 1.11.1 (release-20260930): nixpkgs-unstable still ships 1.11
  # (20250829), and 1.11.1 is a security/bug-fix release (netgame packet
  # validation). Pinning here keeps the patched engine even before
  # nixpkgs bumps; the 20240510 scenario data remains compatible.
  alephone = pkgs.alephone.overrideAttrs (_: {
    version = "1.11.1";
    src = pkgs.fetchurl {
      url = "https://github.com/Aleph-One-Marathon/alephone/releases/download/release-20260930/AlephOne-20260930.tar.bz2";
      hash = "sha256-IxFMP0tCqb518DnDPmiPy7uhpfQyHoNUhKGmdDcirHM=";
    };
  });
  scenarios = [
    {
      pkg = pkgs.alephone-marathon;
      bin = "alephone-marathon";
      desktop = "Marathon";
      comment = "First chapter of the Marathon trilogy";
      icon = "marathon.png";
    }
    {
      pkg = pkgs.alephone-durandal;
      bin = "alephone-marathon-2";
      desktop = "Marathon 2: Durandal";
      comment = "Second chapter of the Marathon trilogy";
      icon = "marathon2.png";
    }
    {
      pkg = pkgs.alephone-infinity;
      bin = "alephone-marathon-infinity";
      desktop = "Marathon Infinity";
      comment = "Third chapter of the Marathon trilogy";
      icon = "marathon-infinity.png";
    }
    {
      # Note: alephone-apotheosis-x is omitted -- it uses
      # requireFile (manual ModDB download, Unfree, nixpkgs
      # marks it unavailable), so it cannot be fetched
      # automatically.
      pkg = pkgs.alephone-eternal;
      bin = "alephone-eternal";
      desktop = "Marathon: Eternal";
      comment = "Picking up from the end of the Marathon trilogy, you find yourself suddenly ninety-four years in the future, in the year 2905";
      icon = "alephone.png";
    }
    {
      pkg = pkgs.alephone-evil;
      bin = "alephone-evil";
      desktop = "Marathon Evil";
      comment = "First conversion for Marathon Infinity";
      icon = "alephone.png";
    }
    {
      pkg = pkgs.alephone-pathways-into-darkness;
      bin = "alephone-pathways-into-darkness";
      desktop = "Pathways into Darkness";
      comment = "Port of the 1993 Mac game Pathways Into Darkness by Bungie to the Aleph One engine";
      icon = "alephone.png";
    }
    {
      pkg = pkgs.alephone-pheonix;
      bin = "alephone-pheonix";
      desktop = "Marathon Phoenix";
      comment = "35-level single player major Marathon conversion";
      icon = "alephone.png";
    }
    {
      pkg = pkgs.alephone-red;
      bin = "alephone-red";
      desktop = "Marathon RED";
      comment = "Survival horror-esque Marathon conversion";
      icon = "alephone.png";
    }
    {
      pkg = pkgs.alephone-rubicon-x;
      bin = "alephone-rubicon-x";
      desktop = "Marathon: Rubicon X";
      comment = "Unofficial fourth chapter of the Marathon series";
      icon = "alephone.png";
    }
    {
      pkg = pkgs.alephone-yuge;
      bin = "alephone-yuge";
      desktop = "Marathon Yuge";
      comment = "30 level Marathon scenario, plus 225 secret levels for many extra hours of gameplay";
      icon = "alephone.png";
    }
  ];

  makeLauncher = scenario: {
    inherit scenario;
    launcher = pkgs.writeShellScriptBin scenario.bin ''
      # Steam's user-session LD_LIBRARY_PATH (steamrtarm64) shadows the
      # Nix RPATHs, so sdl2-compat cannot dlopen libSDL3.so.0. Prepend
      # the Nix SDL3 lib dir so Aleph One finds it.
      export LD_LIBRARY_PATH="${pkgs.sdl3}/lib''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
      exec "${alephone}/bin/alephone" "${scenario.pkg}/data/alephone" "$@"
    '';
  };
  launchers = map makeLauncher scenarios;

  # Each desktop entry points at its launcher's absolute store path,
  # so the KDE menu finds it regardless of PATH.
  entries = lib.listToAttrs (map (item: {
    name = item.scenario.bin;
    value = {
      name = item.scenario.desktop;
      comment = item.scenario.comment;
      exec = "${item.launcher}/bin/${item.scenario.bin}";
      icon = "${alephone.icons}/${item.scenario.icon}";
      categories = [ "Game" ];
    };
  }) launchers);
in
{
  home.packages = [ alephone ] ++ (map (item: item.launcher) launchers);

  xdg.desktopEntries = entries;
}
