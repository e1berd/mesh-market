use gpui_kit::component::{ActiveTheme, h_flex, v_flex};
use gpui_kit::prelude::*;
use gpui_kit::{Context, Div, FontWeight, Role, Stateful, Window, div};

use super::Shell;
use super::shape::Swatch;
use crate::palette::{CHOICES, HUE_STEP, Palette, Scheme, hue_color};
use crate::scale::{around_text, ui};
use crate::settings::{Preferences, Settings};
use crate::{motion, theme};

const COLUMNS: u16 = 3;
const CARD_HEIGHT: f32 = 64.;
const MAX_WIDTH: f32 = 640.;
const HUES: u16 = 360 / HUE_STEP;
const STRIP_HEIGHT: f32 = 52.;
const HUE_HEIGHT: f32 = 32.;

impl Shell {
    pub(super) fn palette_picker(&self, window: &mut Window, cx: &mut Context<Self>) -> Div {
        let preferences = Settings::preferences(cx);
        let cards = CHOICES.map(|(palette, label)| {
            let scheme = Scheme {
                palette,
                ..preferences.scheme()
            };
            palette_card(scheme, label, preferences.palette == palette, window, cx)
        });
        v_flex()
            .max_w(around_text(MAX_WIDTH, cx))
            .gap(ui(12., cx))
            .child(
                div()
                    .id("palettes")
                    .role(Role::RadioGroup)
                    .aria_label("Цвет")
                    .grid()
                    .grid_cols(COLUMNS)
                    .gap(ui(8., cx))
                    .children(cards)
                    .child(hue_strip(preferences, window, cx)),
            )
    }
}

fn palette_card(
    scheme: Scheme,
    label: &'static str,
    is_selected: bool,
    window: &mut Window,
    cx: &mut Context<Shell>,
) -> Stateful<Div> {
    let selected = f32::from(u8::from(is_selected));
    let tint = motion::follow(
        motion::child(&label.into(), "tint"),
        selected,
        motion::EFFECTS,
        window,
        cx,
    );
    let theme = cx.theme();
    let ring = theme.ring;
    let background = motion::mix(theme.muted, theme.accent, tint);
    let ink = motion::mix(theme.foreground, theme.accent_foreground, tint);
    h_flex()
        .id(label)
        .role(Role::RadioButton)
        .aria_label(label)
        .aria_selected(is_selected)
        .tab_index(0)
        .cursor_pointer()
        .min_w_0()
        .h(around_text(CARD_HEIGHT, cx))
        .px(ui(10., cx))
        .gap(ui(12., cx))
        .rounded(ui(20., cx))
        .border_2()
        .border_color(background)
        .bg(background)
        .text_color(ink)
        .focus_visible(move |style| style.border_color(ring))
        .on_click(move |_, window, cx| {
            let changed = Preferences {
                palette: scheme.palette,
                ..Settings::preferences(cx)
            };
            theme::change(changed, Some(window), cx);
        })
        .child(Swatch {
            id: label,
            scheme,
            is_selected,
        })
        .child(
            div()
                .min_w_0()
                .truncate()
                .font_weight(FontWeight::SEMIBOLD)
                .child(label),
        )
}

fn hue_strip(
    preferences: Preferences,
    window: &mut Window,
    cx: &mut Context<Shell>,
) -> Stateful<Div> {
    let selected = preferences.custom_hue;
    let is_custom = preferences.palette == Palette::Custom;
    let is_dark = cx.theme().mode.is_dark();
    let ring = cx.theme().ring;
    let bars: Vec<_> = (0..HUES)
        .map(|index| {
            let hue = index * HUE_STEP;
            let is_selected = is_custom && hue == selected;
            let raised = motion::follow(
                ("hue", usize::from(index)),
                f32::from(u8::from(is_selected)),
                motion::SPATIAL_FAST,
                window,
                cx,
            );
            let height = HUE_HEIGHT + (STRIP_HEIGHT - HUE_HEIGHT) * raised;
            h_flex()
                .id(("hue-cell", usize::from(index)))
                .flex_1()
                .h_full()
                .cursor_pointer()
                .on_click(move |_, window, cx| choose_hue(hue, window, cx))
                .on_mouse_move(move |event, window, cx| {
                    if event.dragging() {
                        choose_hue(hue, window, cx);
                    }
                })
                .child(
                    div()
                        .w_full()
                        .h(ui(height, cx))
                        .rounded(ui(4. + 8. * raised.clamp(0., 1.), cx))
                        .when(index == 0, |bar| bar.rounded_l(ui(HUE_HEIGHT / 2., cx)))
                        .when(index + 1 == HUES, |bar| {
                            bar.rounded_r(ui(HUE_HEIGHT / 2., cx))
                        })
                        .bg(hue_color(hue, is_dark)),
                )
        })
        .collect();
    h_flex()
        .id("custom-hue")
        .role(Role::Slider)
        .aria_label("Оттенок своего цвета")
        .aria_numeric_value(f64::from(selected))
        .aria_min_numeric_value(0.)
        .aria_max_numeric_value(f64::from(360 - HUE_STEP))
        .tab_index(0)
        .col_span(COLUMNS - 1)
        .h(around_text(CARD_HEIGHT, cx))
        .px_1()
        .gap(ui(2., cx))
        .rounded(ui(16., cx))
        .border_2()
        .border_color(gpui_kit::transparent_black())
        .focus_visible(move |style| style.border_color(ring))
        .on_key_down(
            move |event, window, cx| match event.keystroke.key.as_str() {
                "left" => choose_hue((selected + 360 - HUE_STEP) % 360, window, cx),
                "right" => choose_hue((selected + HUE_STEP) % 360, window, cx),
                _ => {}
            },
        )
        .children(bars)
}

fn choose_hue(custom_hue: u16, window: &mut Window, cx: &mut gpui_kit::App) {
    let preferences = Settings::preferences(cx);
    let is_chosen = preferences.palette == Palette::Custom && preferences.custom_hue == custom_hue;
    if !is_chosen {
        let changed = Preferences {
            palette: Palette::Custom,
            custom_hue,
            ..preferences
        };
        theme::change(changed, Some(window), cx);
    }
}
