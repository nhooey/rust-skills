{
  description = "rust-skills: Agent skills for writing Rust, such as pure functional style at a chosen tier of libraries, as a Nix flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    systems.url = "github:nix-systems/default";
    # `agent-skills-nix` is the builder library, not a skill — it turns skill
    # directories into installable flakes and aggregates them via
    # `mkAllSkillsFlake`. It carries zero skill inputs, so keeping it here
    # does not drag the skill mesh into the root lock.
    agent-skills-nix = {
      url = "github:nhooey/agent-skills-nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        treefmt-nix.follows = "treefmt-nix";
      };
    };
    devshell = {
      url = "github:numtide/devshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Declared explicitly even though `agent-skills-nix` already pulls in
    # `treefmt-nix` transitively: this flake owns its formatter toolchain
    # rather than borrowing a dependency's. The consumer above `follows` this
    # input so the whole tree resolves to one version.
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    document-skills = {
      url = "github:nhooey/document-skills";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
        flake-parts.follows = "flake-parts";
        treefmt-nix.follows = "treefmt-nix";
        agent-skills-nix.follows = "agent-skills-nix";
      };
    };
  };

  outputs =
    {
      nixpkgs,
      flake-parts,
      agent-skills-nix,
      ...
    }@inputs:
    let
      # The skills this repo outputs: every skill under ./skills built into
      # per-skill packages plus the base install/preview apps.
      base = agent-skills-nix.lib.mkAllSkillsFlake {
        inherit nixpkgs;
        source = import ./source.nix;
        skillsDir = ./skills;
        packagePrefix = "agent-skill-";
        # Ship the reference pages a SKILL.md links beside it (examples.md,
        # commands.md, ...); by default only SKILL.md, references/ and
        # scripts/ are installed. Lower-case names only, so a skill's
        # README.md stays in the repo for people instead of being installed.
        extraFiles = [ "[a-z]*.md" ];
        extraDirs = [
          "harness"
          "model-tiers"
        ];
        # Name the aggregate by owner+topic (agent-skills-nhooey-rust-all)
        # rather than the owner-wide `agent-skills-nhooey-all`. The owner-wide
        # key would collide across all repos this owner publishes under
        # agent-skills-nixpkgs / nur-packages' last-write-wins `//` merge; the
        # owner+topic name is resolvable and unique, mirroring python-skills's
        # `agent-skills-nhooey-python-all`. The aggregate carries the
        # home-manager `isFlakeSkillsEnv` passthru itself, so `default` is
        # directly installable — no hand-rolled pack.
        name = "agent-skills-nhooey-rust-all";
      };
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = import inputs.systems;
      imports = [
        inputs.devshell.flakeModule
        inputs.treefmt-nix.flakeModule
      ];

      perSystem =
        { system, pkgs, ... }:
        {
          packages = base.packages.${system};

          apps = base.apps.${system};

          # Build every skill package and the aggregate under `nix flake
          # check`, so a skill that fails to build fails the check rather
          # than only `nix build`. `default` is the aggregate again. Then run
          # each skill's "Your preferences" command line against a skill
          # folder symlinked into a fake Nix store.
          checks = removeAttrs base.packages.${system} [ "default" ] // {
            preferences-section-test = pkgs.runCommand "preferences-section-test" { } ''
              ${pkgs.bash}/bin/bash ${./checks/preferences-section-test.sh} ${./skills}
              touch $out
            '';
          };

          # `nix fmt` runs nixfmt over `.nix`, shfmt over `.sh`, yamlfmt over
          # `.yaml` / `.yml`, and markdown-sentence-per-line over `.md`; the
          # module also surfaces a `checks.${system}.treefmt` so `nix flake
          # check` fails on any unformatted file.
          treefmt = {
            projectRootFile = "flake.nix";
            programs = {
              nixfmt.enable = true;
              shfmt.enable = true;
              yamlfmt.enable = true;
            };
            settings.formatter.markdown-sentence-per-line = {
              command = pkgs.lib.getExe inputs.document-skills.packages.${system}.markdown-sentence-per-line;
              includes = [ "*.md" ];
            };
          };

          devshells.default = {
            name = "rust-skills";
            motd = ''
              {bold}{14}🚀 Entering rust-skills dev shell{reset}
              Run {bold}menu{reset} to list available commands.
            '';
            commands = [
              # ci
              {
                name = "check";
                category = "ci";
                help = "Run all flake checks";
                command = "nix flake check";
              }

              # dev
              {
                name = "fmt";
                category = "dev";
                help = "Format all files";
                command = "nix fmt";
              }

              # maintenance
              {
                name = "update-flake";
                category = "maintenance";
                help = "Update flake inputs";
                command = "nix flake update";
              }
            ];
          };
        };
    };
}
