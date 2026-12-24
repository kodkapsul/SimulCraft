# Guidelines & Architecture for Agents

## Project

SimulCraft is a Rust schematic capture and simulation application.
The desktop application uses egui/wgpu (`simulcraft`) and the simulation engine
is separated into `cs-engine`, `cs-mcu`, `cs-qemu`, and `cs-script`.

## Colors and palettes

All UI colors must come from `crates/cs-engine/src/theme.rs`. Do not hardcode
ad-hoc hex colors in components or canvas facades.

## Pin geometry

- Pin stems must end exactly at the component boundary (`pin.plen`).
- Input pins use an inward chevron and output pins use an outward chevron.
- Connected chevrons remain visible instead of hollow tip rings.
- Preserve exact pin lengths for translucent component bodies.

## Rust conventions

- Import structs, enums, traits, and types at the top of a file and use short
  names unless there is an explicit name conflict.
- Prefer importing parent modules for free functions.
- Keep changes surgical and preserve the separation between `simulcraft` and
  the shared engine.

## Verification

Before committing, run `cargo fmt --all`, `cargo fix`, and
`cargo test --workspace` if they have not already been run. Do not commit with
test failures.

## Architectural decisions

Before selecting a complex local workaround where a shared trait or rendering
pipeline extension would substantially simplify current and future usage, ask
the user to choose between the localized fix and the architectural extension.
