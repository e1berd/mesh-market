use gpui_kit::{App, Pixels, Rems, px, rems};

use crate::settings::Settings;

const BASE_TEXT_SIZE: f32 = 16.;

pub fn root_text_size(cx: &App) -> Pixels {
    let (interface, text) = Settings::scales(cx);
    px(BASE_TEXT_SIZE * interface * text)
}

pub fn text(size: f32) -> Rems {
    rems(size / BASE_TEXT_SIZE)
}

pub fn ui(size: f32, cx: &App) -> Pixels {
    let (interface, _) = Settings::scales(cx);
    px(size * interface)
}

pub fn around_text(size: f32, cx: &App) -> Pixels {
    let (interface, text) = Settings::scales(cx);
    px(size * interface * text.max(1.))
}
