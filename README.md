# dotz

[![Built with Nix](https://img.shields.io/static/v1?logo=nixos&logoColor=white&label=&message=Built%20with%20Nix&color=41439a)](https://builtwithnix.org)

My NixOS config, orchestrated by [adios-flake](https://github.com/Mic92/adios-flake) with plain NixOS and [hjem](https://github.com/feel-co/hjem) modules.

> **Note**: This is my development environment, not my primary system.

## Highlights

- **Declarative**: NixOS and user configs via [hjem](https://github.com/feel-co/hjem)
- **Single-Document Hosts**: `hosts/<host>/default.nix` answers "what does this machine run?" at a glance
- **Two-Layer Module Taxonomy**: `nixos/` (system layer, flat optionals) and `hjem/` (user layer, by functional role)
- **Development-ready**: Dev shell with formatting and linting tools
- **Themed**: Dynamic themes with [matugen](https://github.com/InioX/matugen)

## Installation

### On NixOS

```bash
git clone https://github.com/deepzS2/dotfiles.git
cd dotfiles
nix develop

# On devshell
dotz switch <hostname>
```

## Development

Enter the development shell for all tools:

```bash
nix develop # Or use direnv
```

Available commands: `dotz lint` (statix + deadnix), `dotz fmt`, `dotz inspector`, `dotz repl <host>`, `dotz switch <host>`, `dotz boot <host>`, `dotz fetch-url-hash`.

## Credits & Thanks

Special thanks to the amazing NixOS community and these individuals/projects that helped me on this journey:

- [Jet](https://github.com/Michael-C-Buckley/nixos) for helping me through a lot of questions and showing me his configuration
- [Vimjoyer](https://www.youtube.com/@vimjoyer) and [tonybtw](https://www.youtube.com/@tony-btw) for the awesome videos about Nix and NixOS
- [NixOS Wiki](https://nixos.wiki/) for also providing helpful content
- [Misterio77](https://github.com/Misterio77/nix-config), [argos-nothing](https://github.com/argosnothing/nixos-config) for flake structure inspiration
- And the Nix community in general

## References

- [adios-flake](https://github.com/Mic92/adios-flake) - Flake output orchestration without flake-parts overhead
- [adios by adisbladis](https://github.com/adisbladis/adios) - Memoized module system powering adios-flake
- [hjem](https://github.com/feel-co/hjem) - NixOS-integrated home management
