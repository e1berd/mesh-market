use std::borrow::Cow;
use std::rc::Rc;

use gpui_kit::component::{Theme, ThemeMode, ThemeSet};
use gpui_kit::{Anchor, App, Window};

use crate::motion;
use crate::scale;
use crate::settings::{Appearance, Preferences, Settings};

pub const DISPLAY_FONT: &str = "Hopline Display";

const FONTS: [&[u8]; 4] = [
    include_bytes!("../fonts/HoplineText-Regular.ttf"),
    include_bytes!("../fonts/HoplineText-SemiBold.ttf"),
    include_bytes!("../fonts/HoplineText-Bold.ttf"),
    include_bytes!("../fonts/HoplineDisplay-Bold.ttf"),
];

pub fn install(cx: &mut App) {
    if let Err(error) = cx.text_system().add_fonts(FONTS.map(Cow::Borrowed).into()) {
        tracing::warn!(%error, "bundled fonts are unavailable");
    }
    Theme::update(cx, |theme| {
        theme.notification.placement = Anchor::BottomRight;
        theme.motion.spring_control = motion::EFFECTS;
        theme.motion.spring_move = motion::in_pixels(motion::SPATIAL);
    });
    apply(None, cx);
}

fn install_palette(preferences: Preferences, cx: &mut App) {
    let set = serde_json::from_value(preferences.scheme().theme_set());
    let set: ThemeSet = set.expect("a palette fills a valid theme");
    Theme::update(cx, |theme| {
        for config in set.themes.into_iter().map(Rc::new) {
            if config.mode.is_dark() {
                theme.dark_theme = config;
            } else {
                theme.light_theme = config;
            }
        }
    });
}

pub fn apply(window: Option<&mut Window>, cx: &mut App) {
    let preferences = Settings::preferences(cx);
    install_palette(preferences, cx);
    match preferences.appearance {
        Appearance::System => Theme::sync_system_appearance(window, cx),
        Appearance::Light => Theme::change(ThemeMode::Light, window, cx),
        Appearance::Dark => Theme::change(ThemeMode::Dark, window, cx),
    }
    let text_size = scale::root_text_size(cx);
    Theme::update(cx, |theme| theme.font_size = text_size);
    cx.refresh_windows();
}

pub fn change(preferences: Preferences, window: Option<&mut Window>, cx: &mut App) {
    Settings::store(preferences, cx);
    apply(window, cx);
}
