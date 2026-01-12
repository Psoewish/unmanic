{
  description = "Unmanic - Library Optimizer for media files";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";
    flakelight.url = "github:nix-community/flakelight";

    self.submodules = true;
    unmanic-frontend.url = "path:unmanic/webserver/frontend";
    unmanic-frontend.flake = false;
  };

  outputs =
    inputs@{ flakelight, ... }:
    flakelight ./. {
      inherit inputs;
      nixosModule = ./nix/module.nix;
    };
}
