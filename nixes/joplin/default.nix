{ pkgs ? import <nixpkgs> {} }:
let
  joplin-desktop = pkgs.joplin-desktop.overrideAttrs (old: {
    patches = (old.patches or []) ++ [./joplin-desktop-fix-clipboard-electron-44.patch];
  });
in
  joplin-desktop
