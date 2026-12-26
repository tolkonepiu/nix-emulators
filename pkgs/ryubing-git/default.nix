{ lib, stdenv, ryubing, buildDotnetModule, dotnetCorePackages, sdl3, src, version }:
(ryubing.override {
  fetchFromForgejo = _: src;
  buildDotnetModule = args: buildDotnetModule (args // {
    dotnet-sdk = dotnetCorePackages.sdk_10_0-bin;
    dotnet-runtime = dotnetCorePackages.runtime_10_0-bin;
    nugetDeps = ./deps.json;
    runtimeDeps = lib.unique (args.runtimeDeps ++ [ sdl3 ]);
    # Keep the full git test suite on ARM, where it runs serially.
    testFilters = [ ];
  });
}).overrideAttrs (old: {
  pname = "ryubing-git";
  inherit src version;
  patches = (old.patches or [ ]) ++ [ ./dump-default-config.patch ];
  # Older nixpkgs lacks the fontconfig fix; Horizon also needs it on the git source.
  postPatch = (old.postPatch or "") + ''
    substituteInPlace \
      ${lib.optionalString (!(old ? postPatch))
        "Directory.Packages.props src/Ryujinx/Ryujinx.csproj src/Ryujinx.HLE/Ryujinx.HLE.csproj"} \
      src/Ryujinx.Horizon/Ryujinx.Horizon.csproj \
      --replace-fail "SkiaSharp.NativeAssets.Linux.NoDependencies" "SkiaSharp.NativeAssets.Linux"
  '';
  # MSBuild imports Nix's unstable version from the environment during restore.
  dotnetFlags = old.dotnetFlags ++ [ "-p:Version=0.0.0" ];
  versionForDotnet = "0.0.0";
  # The older stable recipe still uses the original desktop entry and icon names.
  preFixup = builtins.replaceStrings [
    "/Ryujinx.desktop" "../misc/Logo.svg"
    "icons/hicolor/scalable" "apps/Ryujinx.svg"
  ] [
    "/app.ryujinx.Ryujinx.desktop" "../misc/Logo.png"
    "icons/hicolor/256x256" "apps/app.ryujinx.Ryujinx.png"
  ] old.preFixup;
  meta = old.meta // {
    changelog = "https://git.ryujinx.app/projects/Ryubing/commits/commit/${src.rev}";
  };
} // lib.optionalAttrs (stdenv.hostPlatform.system == "aarch64-linux") {
  # Parallel NUnit workers segfault the ARM test host; keep the full suite serial.
  dotnetTestFlags = (old.dotnetTestFlags or [ ]) ++ [ "--" "NUnit.NumberOfTestWorkers=0" ];
})
