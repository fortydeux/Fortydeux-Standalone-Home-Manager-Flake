{ config, pkgs, ... }:

{ # steamdeck-home.nix

  imports = [
    ../home-modules/home-commonConfig.nix
    ../home-modules/extra-tools.nix
    ../home-modules/opencode.nix
  ];
  
  home.username = "deck";
  home.homeDirectory = "/home/deck";

  services = {
    caffeine.enable = true;
  };

  nixpkgs.config.allowUnfree = true;

  home.packages = with pkgs; [
    caffeine-ng # Keep computer awake
    warp-terminal # Rust-based AI-enabled terminal
  ];
}
