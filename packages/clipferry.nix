{
  lib,
  fetchFromGitHub,
  rustPlatform,
}:

rustPlatform.buildRustPackage {
  pname = "clipferry";
  version = "0.0.3";

  src = fetchFromGitHub {
    owner = "jmylchreest";
    repo = "clipferry";
    rev = "8db1ea810aa8e526b39d0278988eb1acad673337";
    hash = "sha256-gUPA7fXoBFgRfjDsflEbF1hZOM4G1VT8vGhrBSF4/Tw=";
  };

  cargoHash = "sha256-ov8IL/t7rj9mmONRuGjTZS5JoPCFa+YDQ58zP6g9OVM=";

  meta = {
    description = "X11 and Wayland clipboard bridge";
    homepage = "https://github.com/jmylchreest/clipferry";
    license = lib.licenses.mit;
    mainProgram = "clipferry";
  };
}
