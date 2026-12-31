{
  fetchFromGitHub,
  pcsx2,
  shaderc,
  src,
  version,
}:
(pcsx2.override {
  shaderc = shaderc.overrideAttrs (finalAttrs: _: {
    version = "2026.5";
    src = fetchFromGitHub {
      owner = "google";
      repo = "shaderc";
      rev = "v${finalAttrs.version}";
      hash = "sha256-GlBJxI6fRTlxG8AlE86XfFQw7eQf4wtMdv4vpxZxMNA=";
    };
  });
}).overrideAttrs {
  pname = "pcsx2-git";
  inherit src version;

  postPatch = ''
    substituteInPlace cmake/Pcsx2Utils.cmake \
      --replace-fail 'set(PCSX2_GIT_TAG "")' 'set(PCSX2_GIT_TAG "git-${src.shortRev}")' \
      --replace-fail 'set(PCSX2_GIT_REV "")' 'set(PCSX2_GIT_REV "git-${src.shortRev}")' \
      --replace-fail 'set(PCSX2_GIT_HASH "")' 'set(PCSX2_GIT_HASH "${src.rev}")'
  '';
}
