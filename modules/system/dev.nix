{ pkgs, lib, ... }: {
  environment.systemPackages = with pkgs; [
    # api codegen
    openapi-generator-cli

    # github
    gh
    git-lfs

    # shell tools
    chezmoi      # dotfiles manager
    gnumake
    shellcheck
    shfmt
    hadolint
    yamllint
    actionlint   # GitHub Actions workflows
    pre-commit

    # data tools
    jq
    yq-go      # mikefarah yq v4
    parallel
    dos2unix
    rename
    wdiff
    tree
    watch
    socat
    asciinema
    pv
    dust       # du replacement: visual, sorted tree of disk usage
    duf        # df replacement: colored, grouped filesystem overview
    tealdeer   # `tldr`: concise command examples
    hexpatch   # TUI hex editor with disassembler and ELF/PE parsing

    # network tools
    nmap
    mtr
    dnsutils
    openssl    # s_client, x509: inspect served certificates and chains
    tcpflow
    tcpreplay

    # document tools
    pandoc
    tectonic
    plantuml

    # protobuf
    buf
    protobuf

    # java/jvm (the JDK itself comes from mise, below; these tools are wrapped
    # with their own nixpkgs JDK)
    maven
    scala
    sbt
    coursier   # nvim-metals installs the Metals server through it
    groovy

    # cloud
    awscli2
    azure-cli
    (google-cloud-sdk.withExtraComponents (with google-cloud-sdk.components; [
      gke-gcloud-auth-plugin
      package-go-module
      beta
      terraform-tools
      pubsub-emulator
    ]))
    ssm-session-manager-plugin
    wrangler   # Cloudflare Workers, Pages, R2 and tunnels; it has no DNS commands

    # kubernetes
    (lib.hiPrio kubectl) # win over kubectl bundled by minikube
    kubectx
    k9s
    kubernetes-helm
    helm-docs
    kind
    minikube
    ko
    stern
    argocd
    grpcurl
    kubeconform

    # terraform
    terraform
    opentofu
    terraform-docs
    tflint

    # secrets
    vault
    sops
    age
    age-plugin-yubikey
    gocryptfs

    # linting
    golangci-lint
    eslint

    # C toolchain for cgo and native extensions; language runtimes come from
    # mise (below)
    gcc

    # docker tools
    oxker

    # database
    pgcli

    # ai cli tools: from the nix-ai-tools flake, not nixpkgs, so they track
    # upstream releases instead of the 26.05 freeze (see flake.nix)
    ai-tools.claude-code
    ai-tools.codex
    ai-tools.gemini-cli
    # antigravity-cli is Google's agentic coding CLI (`agy`); separate tool
    # from gemini-cli (`gemini`), both still released upstream
    ai-tools.antigravity-cli

    # git tools
    lazygit
    prek

    # misc
    lynx
    w3m
    postman
    winbox

    # language runtimes: mise, plus `usage`, which mise's generated shell
    # completions call at completion time. Projects pin their own versions
    # (mise.toml, .tool-versions, ...); downloaded runtimes run through nix-ld
    # (modules/system/common.nix). Global versions and the shims PATH entry
    # are user configuration (dotfiles).
    mise
    usage

    # Edge for Playwright's msedge channel; other browsers come from Playwright
    # itself (via mise), Firefox from programs.firefox.
    microsoft-edge

    # Language servers mason does not install for nvim-config, kept on PATH
    # for nvim-lspconfig and other editors. lua-language-server,
    # rust-analyzer and gopls come from mason, pinned by nvim-config's
    # mason-lock.json.
    nil
    typescript-language-server
    vscode-langservers-extracted
    pyright
    jdt-language-server
    tree-sitter
  ];

  # Installs direnv with nix-direnv and the zsh hook.
  programs.direnv.enable = true;

  # Playwright's msedge channel launches a fixed path,
  # /opt/microsoft/msedge/msedge, and `playwright install msedge` needs a
  # .deb package manager. Point that path at the nixpkgs wrapper, which sets
  # the library path the raw binary needs. /opt is on the tmpfs root, so
  # tmpfiles recreates it every boot.
  systemd.tmpfiles.settings."10-msedge"."/opt/microsoft/msedge/msedge"."L+".argument =
    "${pkgs.microsoft-edge}/bin/microsoft-edge-stable";
}
