{
  lib,
  python312,
  pkgs,
  fetchNpmDeps,
  ffmpeg,
  nodejs,
  git,
}:
python312.pkgs.buildPythonPackage rec {
  pname = "unmanic";
  version = "0.3.0";
  format = "setuptools";

  src = ../.;

  # Grab frontend submodule dependencies
  npmDeps = fetchNpmDeps {
    src = ../unmanic/webserver/frontend;
    hash = "sha256-hQN6t0J9oEBJUQDB/YxUjDbeHSQCGDlZno6YCwoz/Xc=";
  };

  nativeBuildInputs = [
    nodejs
    git
  ];

  propagatedBuildInputs = with python312.pkgs; [
    schedule
    (pkgs.callPackage ./dependencies/tornado.nix { })
    marshmallow
    peewee
    (pkgs.callPackage ./dependencies/peewee-migrate.nix { })
    psutil
    requests
    requests-toolbelt
    py-cpuinfo
    watchdog
    inquirer
    swagger-ui-py
    (pkgs.callPackage ./dependencies/json-log-formatter.nix { })
  ];

  dependencies = [
    ffmpeg
  ];

  patches = [
    # Patch npm ci so that it uses an offline cache instead
    # Not doing this will result in errors, as no network access is available during the build process
    ./patches/use_npm_cache.patch

    # Patch the setup to define a subprocess for shebang patching
    # npm run needs this to function.
    ./patches/patch_shebangs.patch
  ];

  preBuild = ''
    # Initialize dummy git repository for automatic versioning
    git init
    git config user.email "build@nix"
    git config user.name "Nix Builder"
    git add -A
    git commit -m "Build version"
    git tag ${version}

    export npm_config_cache=${npmDeps}
  '';

  meta = with lib; {
    description = "Media library optimizer";
    homepage = "https://github.com/Unmanic/unmanic";
    license = licenses.gpl3Only;
    mainProgram = "unmanic";
  };
}
