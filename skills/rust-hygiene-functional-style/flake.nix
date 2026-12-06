{
  description = "rust-hygiene-functional-style: Agent skill — write Rust in pure functional style, at the library tier the user chooses";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    agent-skills-nix = {
      url = "github:nhooey/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, agent-skills-nix, ... }:
    agent-skills-nix.lib.mkSkillFlake {
      inherit nixpkgs;
      source = import ../../source.nix;
      skillName = "rust-hygiene-functional-style";
      description = "Write Rust in pure functional style: pure core, thin effect shell, exhaustive ADTs, typed errors, and preference-selected crate tiers (std, itertools/tap, im/rpds)";
      src = ./.;
      extraDirs = [
        "harness"
        "model-tiers"
      ];
    };
}
