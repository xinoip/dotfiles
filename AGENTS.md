# AI Agent Guidelines

- This repository contains my personal dotfiles and system configurations.
- Void Linux is the primary target. Support for other operating systems are
  secondary.
- It has 2 profiles: "workstation" are for real physical machines, "vm" are for
  virtual machines.
- It has 2 different Chezmoi targets: "home" is for users home, "system" is for
  managing files that are at root level and that generally requires `sudo`.
- Chezmoi is required and is the authoritative tool for managing dotfiles.
- The root Makefile serves as the primary command runner for common operations.
  Inspect it before running commands manually.
