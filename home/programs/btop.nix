{ pkgs, ... }:

let
  btop = pkgs.btop.override {
    cudaSupport = true;
  };
in
{
  home.packages = [ btop ];
}
