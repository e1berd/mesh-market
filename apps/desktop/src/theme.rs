use std::rc::Rc;

use gpui_kit::component::{Theme, ThemeSet};
use gpui_kit::{Anchor, App};

const THEMES: &str = include_str!("../themes/hopline.json");

pub fn install(cx: &mut App) {
    let set: ThemeSet = serde_json::from_str(THEMES).expect("the bundled theme is valid");
    Theme::update(cx, |theme| {
        theme.notification.placement = Anchor::BottomRight;
        for config in set.themes.into_iter().map(Rc::new) {
            if config.mode.is_dark() {
                theme.dark_theme = config;
            } else {
                theme.light_theme = config;
            }
        }
    });
    Theme::sync_system_appearance(None, cx);
}
