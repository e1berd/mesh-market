use std::hash::{DefaultHasher, Hash, Hasher};

use gpui_kit::assets::IconName;
use gpui_kit::component::{ActiveTheme, v_flex};
use gpui_kit::prelude::*;
use gpui_kit::{App, Div, FontWeight, SharedString, div, px};
use hopline_core::DeviceKind;

use crate::theme::DISPLAY_FONT;

pub fn title(text: impl Into<SharedString>, size: f32) -> Div {
    div()
        .font_family(DISPLAY_FONT)
        .font_weight(FontWeight::BOLD)
        .text_size(px(size))
        .line_height(px(size * 1.25))
        .child(text.into())
}

pub fn supporting(text: impl Into<SharedString>, cx: &App) -> Div {
    div()
        .text_color(cx.theme().muted_foreground)
        .child(text.into())
}

pub fn label(text: impl Into<SharedString>, cx: &App) -> Div {
    supporting(text, cx)
        .text_size(px(13.))
        .font_weight(FontWeight::SEMIBOLD)
}

pub fn empty(heading: impl Into<SharedString>, detail: impl Into<SharedString>, cx: &App) -> Div {
    v_flex()
        .flex_1()
        .p_6()
        .gap_2()
        .items_center()
        .justify_center()
        .text_center()
        .child(title(heading, 18.))
        .child(supporting(detail, cx).max_w(px(360.)))
}

pub fn device_icon(kind: DeviceKind) -> IconName {
    match kind {
        DeviceKind::Phone => IconName::Smartphone,
        DeviceKind::Computer => IconName::Monitor,
    }
}

pub fn stable_key(id: &str) -> u64 {
    let mut hasher = DefaultHasher::new();
    id.hash(&mut hasher);
    hasher.finish()
}
