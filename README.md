## Simple Kavita Package based on the package.nix of nixpkgs.

Reason of such: Git tracked package. \

installation method:

```
# In inputs:

    kavita-pkg.url = "github:rPlakama/Kavita-flake";

```

then in configuration.nix
```
    services.kavita = {
      package = inputs.kavita-pkg.packages.${pkgs.stdenv.hostPlatform.system}.kavita;
  };
```
