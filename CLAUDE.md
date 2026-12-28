# Hopline (repository: mesh-market)

Peer-to-peer file transfer between a user's own devices, built on the DashBeam engine (iroh).
Folder sync and streaming come later. `Hopline` is a working name. Clipboard sync is out of scope.

## Layout
- `crates/core` shared Rust core: `Hopline` node API and `Snapshot` state.
- `crates/ffi` flutter_rust_bridge layer. `apps/mobile/lib/bridge` is generated: run `task bridge`.
- `apps/desktop` GPUI app (gpui-kit). `apps/mobile` Flutter app (android, ios).
- `third_party/dashbeam` engine submodule, AGPL-3.0. Do not edit it in place.
- `legacy` the old Mesh Market app, reference only.

Use `task` for everything (`task --list`); run `task check` before finishing.

## Architecture
The engine owns identity, pairing and transfers. The core turns its events into one immutable
`Snapshot` published through a `watch` channel; both apps render the snapshot and call node
methods. No app logic is duplicated in the UIs.

There is no server of ours. The public iroh relay and DNS are replaceable; relayed traffic is
end-to-end encrypted. If a backend is ever needed: podman, `compose.yml`, `Containerfile`.

## Cardinal rule
**Material 3 Expressive, latest spec, everywhere.** Every screen, component, motion, shape,
and color follows M3 Expressive. Use `material_ui` components and M3 `ColorScheme` roles
(`context.colors.*`) — never hard-coded colors.

It must read as *visibly Expressive*, not plain Material 3: expressive shapes (large/varied
corner radii ~28px, stadium buttons), bold and large emphasized type, spring motion via
`motor`, and generous use of container color roles. Plain M3 defaults are not enough.

## Coding rules
- **No explanatory comments.** Code must be self-documenting through naming and structure.
- Code must be easy for a human to read.
- **Max 300 lines per file**; ideally everything fits in 1–2 screens of height.
- **Dark / light / system** theme support, switchable by the user.
- **Use dot shorthands** wherever the language allows (`.system`, `.filled`, `.center`)
  instead of the fully-qualified form.
- **No C/C++ — ever.** This is the one hard rule for native code. Any other language or
  technology (Dart, Rust, Zig, etc.) is acceptable when it measurably improves performance;
  shared logic lives in the Rust core, UI code in Dart or GPUI.

## Flutter gotchas
- Import `package:material_ui/material_ui.dart`, never `package:flutter/material.dart`: they are
  different types and the legacy one does not see our theme.
- Expressive components are opt-in through `StyleVariant.material3Expressive` in `lib/app/theme.dart`.
- Motion uses `motor` 2 through `lib/ui/widgets/springs.dart`, which honours reduced motion.
- `flutter analyze` crashes when the project path has non-ASCII characters; use `dart analyze`.

## Desktop UI
- Layout approved by the user: devices on the left, a dense transfer table on the right, mouse first.
- Motion uses the M3 Expressive springs in `apps/desktop/src/motion.rs` (same stiffness and damping
  as `motor`): `follow` for a changing value, `presence` for something that appears or leaves.
- Sizes go through `apps/desktop/src/scale.rs`, never raw `px`: `ui` for geometry, `text` for type,
  `around_text` for boxes that hold text. The root font size carries both user scales.
- Menus are ours (`view/menu.rs`); the gpui-component dropdowns were rejected by the user.
- Related choices and actions form one connected button group (`view/group.rs`, on mobile
  `widgets/button_group.dart`): full corners at both ends, small corners at the joints.
- Action buttons go through `spring_button`. Colors come only from the theme (see Colours).
- `apps/desktop/fonts` are static cuts of Roboto Flex (SIL OFL), renamed to `Hopline Text/Display`.

## Transfer screen
One screen for sending, receiving and the result, in both apps: a ring that closes, then a shape that
springs into a check mark (`view/hero.rs`, `widgets/transfer_hero.dart`, same numbers in both).
- Mobile opens it after the user sends or accepts; a trusted device's files never open it by themselves.
- Desktop opens it only by clicking a row.
- Speed and duration are measured once, in `crates/core/src/pace.rs`.
- A text travels as a transfer with `is_text`; never show its staged file name.

## Colours
- The default palette is «Океан» (`apps/desktop/themes/hopline.json`, the brand seed on mobile). The user
  rejected replacing it. On Android the untouched default is the wallpaper palette, as before.
- The other palettes are hues plus a table of tones: `apps/desktop/src/palette.rs` and
  `apps/mobile/lib/app/palette.dart`, same numbers in both.
- Primary means sending, tertiary means receiving: use `view/tint.rs` and `ui/tint.dart`.

## Lists and sharing by code
- Transfers are split into plain text tabs «Отправленные» / «Полученные»; sending or accepting switches the tab.
- `crates/core/src/broadcast.rs` keeps one share open for any number of receivers until it is stopped.
  It is not a transfer record: it lives in `Snapshot::broadcast` and is the first row of the sent list.
- While sharing, waves spread from the code card and the emblem turns slowly: the only endless motion, so a
  running share is told apart from an idle page. The QR itself never moves.
- Downloads by code go to `<receive dir>/По коду/<number>`, so a stranger's names never meet existing files.
- QR codes are drawn by our painters (`view/qr.rs`, `widgets/qr_painter.dart`) on the light fixed colour in
  both themes; the card under them shows and copies the code.
- `cargo run -p hopline-core --example by_code` is the second side for checking this by hand.

## Logs
- The desktop hides `iroh::protocol` warnings by default. "accepting failed: authentication failed" is
  a late handshake retransmission for a connection this side already dropped, not a pairing failure.
  `zbus::proxy` warnings about a missing portal request object are hidden too: the desktop portal has
  already closed the request.
  Run with `RUST_LOG=warn` to see everything.
- "The relay is rate-limiting this endpoint" means data is going through the public relay, not directly.

## Sync rules (when it is built)
Known failures of the old engine that must not return: a missing folder read as mass deletion,
remote deletes applied over concurrent edits, conflicts that leave the original path diverged,
and whole files held in memory.
