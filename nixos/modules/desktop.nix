{ inputs, pkgs, ... }:

let
  system = pkgs.stdenv.hostPlatform.system;
  llm-agents = inputs.llm-agents.packages.${system};
  zen-browser = inputs.zen-browser.packages.${system};

  # aroum/che: fork de yazi cuyo empaquetado nix está desactualizado
  # (usa `cargo xtask`, que no existe, y espera bin/yazi en vez de bin/che).
  cheInput = inputs.che.packages.${system};
  # Su rust-overlay fijado trae rustc < 1.95 (sin if-let guards): usamos el del sistema.
  che = (cheInput.yazi-unwrapped.override { inherit (pkgs) rustPlatform; }).overrideAttrs (old: {
    pname = "che";
    buildPhase = ""; # vacío => cargoBuildHook por defecto
    nativeBuildInputs = old.nativeBuildInputs ++ [ pkgs.makeWrapper pkgs.pkg-config ];
    # nixpkgs 26.11 exporta RUSTONIG_SYSTEM_LIBONIG: onig_sys enlaza la oniguruma del sistema.
    buildInputs = (old.buildInputs or [ ]) ++ [ pkgs.oniguruma ];
    # El test package::git::tests::test_materialize_git_and_legacy_symlinks invoca `git`.
    nativeCheckInputs = (old.nativeCheckInputs or [ ]) ++ [ pkgs.git ];
    env = old.env // { CHE_GEN_COMPLETIONS = "1"; };
    postInstall = ''
      installShellCompletion --cmd che \
        --bash ./yazi-boot/completions/che.bash \
        --fish ./yazi-boot/completions/che.fish \
        --zsh  ./yazi-boot/completions/_che
      install -Dm644 assets/che.desktop -t $out/share/applications
      wrapProgram $out/bin/che \
        --prefix PATH : ${pkgs.lib.makeBinPath cheInput.yazi.passthru.runtimePaths}
    '';
  });
in
{
  imports = [
    inputs.umbriel.nixosModules.default
    inputs.noctalia.nixosModules.default
    ./media.nix
    ./plex.nix
  ];

  # Graphics & acceleration
  hardware.graphics = {
    enable = true;

    extraPackages = with pkgs; [
      intel-media-driver
    ];
  };

  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      carapace _carapace fish | source
    '';
  };

  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep-since 4d --keep 3";
    flake = "/home/rleblic/dotfiles";
  };

  # Wayland compositor
  programs.umbriel.enable = true;

  # Desktop shell
  programs.noctalia = {
    enable = true;
    recommendedServices.enable = false;
  };

  programs.zoxide = {
    enable = true;
    enableFishIntegration = true;
  };

  programs.chromium.enable = true;

  # Desktop services
  services.pipewire = {
    enable = true;
    pulse.enable = true;
    alsa.enable = true;
  };

  programs.yazi = {
    enable = true;
  };

  security.rtkit.enable = true;
  services.upower.enable = true;

  # Keyboard layout
  services.xserver.xkb = {
    layout = "us";
    variant = "mac";
  };

  environment.systemPackages = with pkgs; [
    kitty
    xwayland
    wl-clipboard
    xdg-utils
    stow
    ripgrep
    firefox
    carapace
    zellij
    fishPlugins.hydro
    fishPlugins.fzf-fish
    fzf
    chromium
    google-chrome
    ghostty
    zen-browser.default
    tuios
    llm-agents.claude-code
    jujutsu
    git
    vim
    helix
    wget
    curl
    pciutils
    usbutils
    parted
    qemu
    telegram-desktop
    che
  ];

  fonts.enableDefaultPackages = true;
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];

  fonts.fontconfig = {
    subpixel.rgba = "rgb";
  };
}
