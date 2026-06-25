{ pkgs ? import <nixpkgs> { } }:
{
  kavita = pkgs.callPackage ./package.nix { };
}
