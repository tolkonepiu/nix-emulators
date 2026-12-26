{ lib, stdenv, ryubing, buildDotnetModule, dotnetCorePackages, sdl3, src, version }:
(ryubing.override {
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
  # Match stable's fontconfig fix, including the git source's Horizon reference.
  postPatch = ''
    substituteInPlace Directory.Packages.props src/Ryujinx/Ryujinx.csproj \
      src/Ryujinx.HLE/Ryujinx.HLE.csproj src/Ryujinx.Horizon/Ryujinx.Horizon.csproj \
      --replace-fail "SkiaSharp.NativeAssets.Linux.NoDependencies" "SkiaSharp.NativeAssets.Linux"
  '';
  # MSBuild imports Nix's unstable version from the environment during restore.
  dotnetFlags = old.dotnetFlags ++ [ "-p:Version=0.0.0" ];
  versionForDotnet = "0.0.0";
  # Use the git source's renamed desktop entry and PNG icon.
  preFixup = builtins.replaceStrings [
    "${old.src}" "./Ryujinx.desktop" "/applications/Ryujinx.desktop" "../misc/Logo.svg"
    "icons/hicolor/scalable" "apps/Ryujinx.svg"
  ] [
    "${src}" "./app.ryujinx.Ryujinx.desktop" "/applications/app.ryujinx.Ryujinx.desktop" "../misc/Logo.png"
    "icons/hicolor/256x256" "apps/app.ryujinx.Ryujinx.png"
  ] old.preFixup;
  meta = old.meta // {
    changelog = "https://git.ryujinx.app/projects/Ryubing/commits/commit/${src.rev}";
  };
} // lib.optionalAttrs (stdenv.hostPlatform.system == "aarch64-linux") {
  # Parallel NUnit workers segfault the ARM test host; keep the full suite serial.
  dotnetTestFlags = (old.dotnetTestFlags or [ ]) ++ [ "--" "NUnit.NumberOfTestWorkers=0" ];
})
