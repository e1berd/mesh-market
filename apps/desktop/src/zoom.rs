use gpui_kit::{App, KeyBinding, actions};

use crate::settings::{DEFAULT_SCALE, Preferences, Settings, Zoom};
use crate::theme;

actions!(hopline, [ZoomIn, ZoomOut, ZoomReset]);

macro_rules! shortcut {
    ($key:literal) => {
        if cfg!(target_os = "macos") {
            concat!("cmd-", $key)
        } else {
            concat!("ctrl-", $key)
        }
    };
}

pub fn install(cx: &mut App) {
    cx.bind_keys([
        KeyBinding::new(shortcut!("="), ZoomIn, None),
        KeyBinding::new(shortcut!("+"), ZoomIn, None),
        KeyBinding::new(shortcut!("-"), ZoomOut, None),
        KeyBinding::new(shortcut!("0"), ZoomReset, None),
    ]);
    cx.on_action(|_: &ZoomIn, cx| change(cx, |preferences| preferences.zoomed(Zoom::In)));
    cx.on_action(|_: &ZoomOut, cx| change(cx, |preferences| preferences.zoomed(Zoom::Out)));
    cx.on_action(|_: &ZoomReset, cx| {
        change(cx, |preferences| Preferences {
            interface_scale: DEFAULT_SCALE,
            ..preferences
        });
    });
}

fn change(cx: &mut App, adjust: impl FnOnce(Preferences) -> Preferences) {
    theme::change(adjust(Settings::preferences(cx)), None, cx);
}

#[cfg(test)]
mod tests {
    use std::path::Path;

    use gpui_kit::TestAppContext;

    use super::*;

    #[gpui_kit::test]
    fn shortcuts_are_valid(cx: &mut TestAppContext) {
        cx.update(|cx| {
            cx.set_global(Settings::load(Path::new("missing")));
            install(cx);
        });
    }
}
