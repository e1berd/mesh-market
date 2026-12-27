use gpui_kit::assets::IconName;
use gpui_kit::component::{ActiveTheme, Icon, Sizable, h_flex, v_flex};
use gpui_kit::prelude::*;
use gpui_kit::{App, Div, FontWeight, SharedString, div, px};
use hopline_core::DeviceKind;

pub fn page_title(title: &'static str) -> Div {
    div()
        .text_size(px(30.))
        .line_height(px(38.))
        .font_weight(FontWeight::BOLD)
        .child(title)
}

pub fn section(title: &'static str, cx: &App) -> Div {
    v_flex().gap_2().child(
        div()
            .px_2()
            .text_sm()
            .font_weight(FontWeight::SEMIBOLD)
            .text_color(cx.theme().primary)
            .child(title),
    )
}

pub fn card(cx: &App) -> Div {
    v_flex()
        .w_full()
        .p_4()
        .gap_3()
        .rounded(px(24.))
        .bg(cx.theme().muted)
}

pub fn badge(icon: IconName, is_prominent: bool, cx: &App) -> Div {
    let theme = cx.theme();
    let (background, foreground) = if is_prominent {
        (theme.primary, theme.primary_foreground)
    } else {
        (theme.accent, theme.accent_foreground)
    };
    h_flex()
        .size(px(48.))
        .flex_shrink_0()
        .justify_center()
        .rounded(px(16.))
        .bg(background)
        .text_color(foreground)
        .child(Icon::new(icon).large())
}

pub fn heading(title: impl Into<SharedString>, detail: impl Into<SharedString>, cx: &App) -> Div {
    v_flex()
        .flex_1()
        .min_w_0()
        .child(
            div()
                .truncate()
                .font_weight(FontWeight::SEMIBOLD)
                .child(title.into()),
        )
        .child(
            div()
                .truncate()
                .text_sm()
                .text_color(cx.theme().muted_foreground)
                .child(detail.into()),
        )
}

pub fn empty(
    icon: IconName,
    title: &'static str,
    detail: impl Into<SharedString>,
    cx: &App,
) -> Div {
    v_flex()
        .w_full()
        .py_12()
        .gap_3()
        .items_center()
        .text_center()
        .child(badge(icon, false, cx))
        .child(
            div()
                .text_lg()
                .font_weight(FontWeight::SEMIBOLD)
                .child(title),
        )
        .child(
            div()
                .max_w(px(420.))
                .text_sm()
                .text_color(cx.theme().muted_foreground)
                .child(detail.into()),
        )
}

pub fn device_icon(kind: DeviceKind) -> IconName {
    match kind {
        DeviceKind::Phone => IconName::Smartphone,
        DeviceKind::Computer => IconName::Monitor,
    }
}
