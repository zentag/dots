{
  self,
  inputs,
  ...
}: {
  flake.nixosModules.frc = {
    config,
    pkgs,
    ...
  }: {
    imports = [
      (self.lib.hm config.username "frc")
    ];

    # GradleRIO downloads prebuilt WPILib/vendor JNI libraries for `simulateJava`
    # that expect an FHS layout, so they can't find libstdc++ etc. on NixOS.
    # nix-ld gives them a working dynamic loader instead.
    # Docs: https://github.com/frc4451/frc-nix/blob/season/2026/docs/simulation-gui.md
    environment.systemPackages = [
      self.packages.${pkgs.stdenv.hostPlatform.system}.simulate
    ];

    programs.nix-ld = {
      enable = true;
      libraries = with pkgs; [
        libGL # needed if the WPILib sim GUI window is opened
      ];
    };

    # nixpkgs bug: vtk 9.5's postPatch renames the vendored pegtl module to vtkpegtl,
    # but the flag disabling the external dep still uses the old name, so the build
    # looks for system PEGTL and fails. Remove once fixed upstream.
    nixpkgs.overlays = [
      (_: prev: {
        vtk_9_5 = prev.vtk_9_5.overrideAttrs (old: {
          cmakeFlags = old.cmakeFlags ++ [(prev.lib.cmakeBool "VTK_MODULE_USE_EXTERNAL_VTK_vtkpegtl" false)];
        });
      })
    ];
  };
  flake.homeModules.frc = {pkgs, ...}: {
    home.packages = with inputs.frc.packages.${pkgs.stdenv.hostPlatform.system}; [
      advantagescope
      choreo
      pathplanner
      elastic-dashboard
      sysid
      wpical
      inputs.opends.packages.${pkgs.stdenv.hostPlatform.system}.opends
    ];
  };
}
