use gpui_kit::assets::IconName;
use gpui_kit::component::button::ButtonVariants;
use gpui_kit::component::input::Input;
use gpui_kit::component::{ActiveTheme, Icon, TitleBar, h_flex};
use gpui_kit::prelude::*;
use gpui_kit::{Context, MouseButton, div, relative};

use super::button::spring_button;
use super::sidebar::{MAX_WINDOW_SHARE, SIDEBAR_WIDTH};
use super::{Shell, parts};
use crate::scale::{around_text, ui};
use crate::settings::{Appearance, Preferences, Settings};
use crate::theme;

impl Shell {
    pub(super) fn toolbar(&self, cx: &mut Context<Self>) -> TitleBar {
        TitleBar::new().h(around_text(48., cx)).child(
            h_flex()
                .flex_1()
                .min_w_0()
                .h_full()
                .child(
                    parts::title("Hopline", 15.)
                        .flex_shrink_0()
                        .w(ui(SIDEBAR_WIDTH - 6., cx))
                        .max_w(relative(MAX_WINDOW_SHARE)),
                )
                .child(
                    div()
                        .flex_1()
                        .min_w_0()
                        .max_w(around_text(340., cx))
                        .on_mouse_down(MouseButton::Left, |_, _, cx| cx.stop_propagation())
                        .child(self.search_field(cx)),
                )
                .child(div().flex_1())
                .child(theme_toggle(cx)),
        )
    }

    fn search_field(&self, cx: &mut Context<Self>) -> impl IntoElement + use<> {
        let theme = cx.theme();
        let height = around_text(34., cx);
        Input::new(&self.search)
            .aria_label("Поиск по файлам")
            .prefix(
                Icon::new(IconName::Search)
                    .size(ui(16., cx))
                    .text_color(theme.muted_foreground),
            )
            .cleanable(true)
            .bordered(false)
            .h(height)
            .rounded(height / 2.)
            .bg(theme.muted)
    }
}

fn theme_toggle(cx: &mut Context<Shell>) -> impl IntoElement + use<> {
    let (icon, label, appearance) = if cx.theme().mode.is_dark() {
        (IconName::Sun, "Светлая тема", Appearance::Light)
    } else {
        (IconName::Moon, "Тёмная тема", Appearance::Dark)
    };
    div()
        .on_mouse_down(MouseButton::Left, |_, _, cx| cx.stop_propagation())
        .child(
            spring_button("theme-toggle", 34., |button| {
                button
                    .ghost()
                    .icon(icon)
                    .tooltip(label)
                    .accessibility_label(label)
                    .on_click(move |_, window, cx| {
                        let changed = Preferences {
                            appearance,
                            ..Settings::preferences(cx)
                        };
                        theme::change(changed, Some(window), cx);
                    })
            })
            .square(),
        )
}
