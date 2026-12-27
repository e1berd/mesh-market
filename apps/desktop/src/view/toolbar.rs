use gpui_kit::assets::IconName;
use gpui_kit::component::button::{Button, ButtonVariants};
use gpui_kit::component::input::Input;
use gpui_kit::component::menu::{DropdownMenu, PopupMenuItem};
use gpui_kit::component::{ActiveTheme, Icon, TitleBar, h_flex};
use gpui_kit::prelude::*;
use gpui_kit::{Anchor, Context, MouseButton, div, px};

use super::sidebar::SIDEBAR_WIDTH;
use super::{Shell, parts};
use crate::settings::{Appearance, Settings};
use crate::theme;

const APPEARANCES: [(Appearance, &str, IconName); 3] = [
    (Appearance::System, "Как в системе", IconName::SunMoon),
    (Appearance::Light, "Светлая тема", IconName::Sun),
    (Appearance::Dark, "Тёмная тема", IconName::Moon),
];

impl Shell {
    pub(super) fn toolbar(&self, cx: &mut Context<Self>) -> TitleBar {
        TitleBar::new().h(px(48.)).child(
            h_flex()
                .flex_1()
                .min_w_0()
                .h_full()
                .child(parts::title("Hopline", 15.).w(px(SIDEBAR_WIDTH - 6.)))
                .child(
                    div()
                        .flex_1()
                        .min_w_0()
                        .max_w(px(340.))
                        .on_mouse_down(MouseButton::Left, |_, _, cx| cx.stop_propagation())
                        .child(self.search_field(cx)),
                )
                .child(div().flex_1())
                .child(appearance_menu(cx)),
        )
    }

    fn search_field(&self, cx: &mut Context<Self>) -> impl IntoElement + use<> {
        let theme = cx.theme();
        Input::new(&self.search)
            .aria_label("Поиск по файлам")
            .prefix(
                Icon::new(IconName::Search)
                    .size(px(16.))
                    .text_color(theme.muted_foreground),
            )
            .cleanable(true)
            .bordered(false)
            .h(px(34.))
            .rounded(px(17.))
            .bg(theme.muted)
    }
}

fn appearance_menu(cx: &mut Context<Shell>) -> impl IntoElement + use<> {
    let current = Settings::appearance(cx);
    let icon = APPEARANCES
        .into_iter()
        .find_map(|(appearance, _, icon)| (appearance == current).then_some(icon))
        .unwrap_or(IconName::SunMoon);
    div()
        .on_mouse_down(MouseButton::Left, |_, _, cx| cx.stop_propagation())
        .child(
            Button::new("appearance")
                .ghost()
                .icon(icon)
                .tooltip("Тема")
                .accessibility_label("Тема")
                .dropdown_menu_with_anchor(Anchor::TopRight, move |menu, _, _| {
                    APPEARANCES
                        .into_iter()
                        .fold(menu, |menu, (appearance, label, icon)| {
                            menu.item(
                                PopupMenuItem::new(label)
                                    .icon(icon)
                                    .checked(appearance == current)
                                    .on_click(move |_, window, cx| {
                                        Settings::set_appearance(appearance, cx);
                                        theme::apply(Some(window), cx);
                                    }),
                            )
                        })
                }),
        )
}
