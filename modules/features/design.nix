{self, ...}: {
  flake.nixosModules.design = {
    config,
    pkgs,
    ...
  }: {
    imports = [
      (self.lib.hm config.username "design")
    ];
    programs.java.enable = true;
    programs.java.package = pkgs.jdk25;

    # nixpkgs bug: vtk 9.5's postPatch renames the vendored pegtl module to vtkpegtl,
    # but the flag disabling the external dep still uses the old name, so the build
    # looks for system PEGTL and fails. Remove once fixed upstream.
    nixpkgs.overlays = [
      (final: prev: {
        vtk_9_5 = prev.vtk_9_5.overrideAttrs (old: {
          cmakeFlags = old.cmakeFlags ++ [(prev.lib.cmakeBool "VTK_MODULE_USE_EXTERNAL_VTK_vtkpegtl" false)];
        });
      })
    ];
  };
  flake.homeModules.design = {pkgs, ...}: {
    home.packages = with pkgs; [
      cura-appimage
      freecad
      kicad
      prusa-slicer
    ];
  };
}
