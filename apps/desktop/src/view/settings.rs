use gpui_kit::assets::IconName;
use gpui_kit::component::button::ButtonVariants;
use gpui_kit::component::{ActiveTheme, Disableable, h_flex, v_flex};
use gpui_kit::prelude::*;
use gpui_kit::{Context, Div, FontWeight, Stateful, Window, div};

use super::button::spring_button;
use super::segments::{Segment, Segments};
use super::{Shell, parts};
use crate::scale::ui;
use crate::settings::{Appearance, INTERFACE_SCALES, Preferences, Settings, TEXT_SCALES};
use crate::theme;

const APPEARANCES: [(Appearance, &str, IconName); 3] = [
    (Appearance::System, "Как в системе", IconName::SunMoon),
    (Appearance::Light, "Светлая", IconName::Sun),
    (Appearance::Dark, "Тёмная", IconName::Moon),
];

impl Shell {
    pub(super) fn settings_page(
        &self,
        window: &mut Window,
        cx: &mut Context<Self>,
    ) -> Stateful<Div> {
        let preferences = Settings::preferences(cx);
        let appearances = APPEARANCES
            .into_iter()
            .map(|(value, label, icon)| Segment {
                value,
                label: label.into(),
                icon: Some(icon),
            })
            .collect();
        v_flex()
            .id("settings")
            .flex_1()
            .min_h_0()
            .overflow_y_scroll()
            .p(ui(20., cx))
            .gap(ui(28., cx))
            .child(parts::title("Настройки", 22.))
            .child(section("Тема", None, cx).child(Segments::new(
                "appearance",
                "Тема",
                preferences.appearance,
                appearances,
                move |appearance, window, cx| {
                    let changed = Preferences {
                        appearance,
                        ..Settings::preferences(cx)
                    };
                    theme::change(changed, Some(window), cx);
                },
            )))
            .child(section("Цвет", None, cx).child(self.palette_picker(window, cx)))
            .child(
                section(
                    "Масштаб интерфейса",
                    Some("Меняет всё окно. С клавиатуры: Ctrl и +, − или 0"),
                    cx,
                )
                .child(Segments::new(
                    "interface-scale",
                    "Масштаб интерфейса",
                    preferences.interface_scale,
                    percents(&INTERFACE_SCALES),
                    move |interface_scale, window, cx| {
                        let changed = Preferences {
                            interface_scale,
                            ..Settings::preferences(cx)
                        };
                        theme::change(changed, Some(window), cx);
                    },
                )),
            )
            .child(
                section(
                    "Размер текста",
                    Some("Меняет только текст, поверх масштаба интерфейса"),
                    cx,
                )
                .child(Segments::new(
                    "text-scale",
                    "Размер текста",
                    preferences.text_scale,
                    percents(&TEXT_SCALES),
                    move |text_scale, window, cx| {
                        let changed = Preferences {
                            text_scale,
                            ..Settings::preferences(cx)
                        };
                        theme::change(changed, Some(window), cx);
                    },
                )),
            )
            .child(
                h_flex().child(spring_button("reset-settings", 40., |button| {
                    button
                        .secondary()
                        .px_4()
                        .label("Сбросить настройки")
                        .disabled(preferences == Preferences::default())
                        .on_click(|_, window, cx| {
                            theme::change(Preferences::default(), Some(window), cx);
                        })
                })),
            )
    }
}

fn section(title: &'static str, detail: Option<&'static str>, cx: &Context<Shell>) -> Div {
    v_flex().gap(ui(10., cx)).child(
        v_flex()
            .child(
                div()
                    .font_weight(FontWeight::SEMIBOLD)
                    .text_color(cx.theme().foreground)
                    .child(title),
            )
            .children(detail.map(|detail| parts::supporting(detail, cx))),
    )
}

fn percents(scales: &[u16]) -> Vec<Segment<u16>> {
    scales
        .iter()
        .map(|scale| Segment {
            value: *scale,
            label: format!("{scale}%").into(),
            icon: None,
        })
        .collect()
}
