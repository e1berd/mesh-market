use gpui_kit::assets::IconName;
use gpui_kit::component::input::{Escape, Input, InputEvent};
use gpui_kit::component::{ActiveTheme, Icon, h_flex, v_flex};
use gpui_kit::prelude::*;
use gpui_kit::{AnyElement, Context, Div, Focusable, FontWeight, Role, Window, div};

use super::{Shell, parts};
use crate::motion;
use crate::scale::{around_text, text, ui};

const NAME_HEIGHT: f32 = 36.;
const ENTER_TRAVEL: f32 = 8.;

impl Shell {
    pub(super) fn this_device(&self, window: &mut Window, cx: &mut Context<Self>) -> Div {
        let name = if self.is_renaming {
            self.name_field(window, cx)
        } else {
            self.name_row(cx)
        };
        v_flex()
            .flex_shrink_0()
            .pt_2()
            .pb_1()
            .child(
                parts::label("Это устройство", cx)
                    .px_3()
                    .truncate()
                    .text_size(text(12.5)),
            )
            .child(name)
    }

    fn name_row(&self, cx: &mut Context<Self>) -> AnyElement {
        let name = self.session.read(cx).snapshot.me.name.clone();
        let (hover, ring) = (cx.theme().list_hover, cx.theme().ring);
        h_flex()
            .id("rename-this-device")
            .role(Role::Button)
            .aria_label(format!("Изменить имя этого устройства, сейчас {name}"))
            .tab_index(0)
            .cursor_pointer()
            .h(around_text(NAME_HEIGHT, cx))
            .px(ui(10., cx))
            .gap_2()
            .rounded(ui(12., cx))
            .border_2()
            .border_color(gpui_kit::transparent_black())
            .hover(move |style| style.bg(hover))
            .focus_visible(move |style| style.border_color(ring))
            .on_click(cx.listener(|this, _, window, cx| this.start_renaming(window, cx)))
            .child(
                div()
                    .flex_1()
                    .min_w_0()
                    .truncate()
                    .font_weight(FontWeight::SEMIBOLD)
                    .child(name),
            )
            .child(
                Icon::new(IconName::Pencil)
                    .size(ui(15., cx))
                    .text_color(cx.theme().muted_foreground),
            )
            .into_any_element()
    }

    fn name_field(&self, window: &mut Window, cx: &mut Context<Self>) -> AnyElement {
        let entered = motion::presence("name-field", true, motion::SPATIAL_FAST, window, cx);
        div()
            .relative()
            .top(ui(ENTER_TRAVEL * (1. - entered), cx))
            .on_action(cx.listener(|this, _: &Escape, _, cx| {
                this.is_renaming = false;
                cx.notify();
            }))
            .on_mouse_down_out(cx.listener(|this, _, window, cx| {
                window.blur(cx);
                this.finish_renaming(cx);
            }))
            .child(
                Input::new(&self.name_input)
                    .aria_label("Имя этого устройства")
                    .h(around_text(NAME_HEIGHT, cx))
                    .rounded(ui(12., cx)),
            )
            .into_any_element()
    }

    fn start_renaming(&mut self, window: &mut Window, cx: &mut Context<Self>) {
        let name = self.session.read(cx).snapshot.me.name.clone();
        self.name_input.update(cx, |input, cx| {
            input.set_value(name, window, cx);
            input.select_all(window, cx);
        });
        window.focus(&self.name_input.focus_handle(cx), cx);
        self.is_renaming = true;
        cx.notify();
    }

    pub(super) fn handle_name_event(&mut self, event: &InputEvent, cx: &mut Context<Self>) {
        if matches!(event, InputEvent::PressEnter { .. } | InputEvent::Blur) {
            self.finish_renaming(cx);
        }
    }

    fn finish_renaming(&mut self, cx: &mut Context<Self>) {
        if !self.is_renaming {
            return;
        }
        self.is_renaming = false;
        cx.notify();
        let name = self.name_input.read(cx).value().trim().to_owned();
        if !name.is_empty() && name != self.session.read(cx).snapshot.me.name {
            self.session.update(cx, |session, cx| {
                session.run(
                    move |node| async move { node.rename(&name) },
                    |_, _, _| {},
                    cx,
                );
            });
        }
    }
}
