use std::hash::{DefaultHasher, Hash, Hasher};

use gpui_kit::assets::IconName;
use gpui_kit::component::{ActiveTheme, v_flex};
use gpui_kit::prelude::*;
use gpui_kit::{App, Div, FontWeight, SharedString, div};
use hopline_core::{DeviceKind, Transfer};

use crate::scale::{text, ui};
use crate::theme::DISPLAY_FONT;

pub fn title(content: impl Into<SharedString>, size: f32) -> Div {
    div()
        .font_family(DISPLAY_FONT)
        .font_weight(FontWeight::BOLD)
        .text_size(text(size))
        .line_height(text(size * 1.25))
        .child(content.into())
}

pub fn supporting(content: impl Into<SharedString>, cx: &App) -> Div {
    div()
        .text_color(cx.theme().muted_foreground)
        .child(content.into())
}

pub fn label(content: impl Into<SharedString>, cx: &App) -> Div {
    supporting(content, cx)
        .text_size(text(13.))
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
        .child(supporting(detail, cx).max_w(ui(360., cx)))
}

pub fn device_icon(kind: DeviceKind) -> IconName {
    match kind {
        DeviceKind::Phone => IconName::Smartphone,
        DeviceKind::Computer => IconName::Monitor,
    }
}

pub fn transfer_icon(transfer: &Transfer) -> IconName {
    if transfer.is_text {
        IconName::MessageSquareText
    } else {
        IconName::File
    }
}

pub fn stable_key(id: &str) -> u64 {
    let mut hasher = DefaultHasher::new();
    id.hash(&mut hasher);
    hasher.finish()
}
