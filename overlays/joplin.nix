# FIXME:
# Temporary overlay applying https://github.com/NixOS/nixpkgs/pull/598659
# until it is merged: pin Electron 43 for Joplin.
#
# The clipboard module is inaccessible starting from Electron 44:
# https://github.com/laurent22/joplin/issues/17288
# https://github.com/NixOS/nixpkgs/issues/597420
final: prev: {
  joplin-desktop = prev.joplin-desktop.override {
    electron = final.electron_43;
  };
}
