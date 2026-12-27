use gpui_kit::component::button::ButtonVariants;
use gpui_kit::component::input::{InputEvent, Textarea, TextareaState};
use gpui_kit::component::{ActiveTheme, WindowExt, h_flex, v_flex};
use gpui_kit::prelude::*;
use gpui_kit::{Context, Entity, Focusable, Subscription, Window};
use hopline_core::MAX_TEXT_BYTES;

use super::button::spring_button;
use super::pairing::{rising, surface};
use super::{Shell, parts};
use crate::scale::{around_text, text};
use crate::session::Session;

const FIELD_HEIGHT: f32 = 180.;

struct ComposePanel {
    session: Entity<Session>,
    device_id: String,
    input: Entity<TextareaState>,
    is_too_long: bool,
    _subscription: Subscription,
}

impl Shell {
    pub(super) fn compose_text(
        &mut self,
        device_id: String,
        window: &mut Window,
        cx: &mut Context<Self>,
    ) {
        let session = self.session.clone();
        let panel = cx.new(|cx| ComposePanel::new(session, device_id, window, cx));
        let focus = panel.read(cx).input.focus_handle(cx);
        window.open_dialog(cx, move |dialog, window, cx| {
            let content = rising("compose-text", window, cx).child(panel.clone());
            surface(dialog, "Отправить текст", 520., window, cx).child(content)
        });
        window.focus(&focus, cx);
    }
}

impl ComposePanel {
    fn new(
        session: Entity<Session>,
        device_id: String,
        window: &mut Window,
        cx: &mut Context<Self>,
    ) -> Self {
        let input = cx.new(|cx| {
            TextareaState::new(window, cx).placeholder("Ссылка, код или любой другой текст")
        });
        let subscription =
            cx.subscribe_in(&input, window, |this, _, event, window, cx| match event {
                InputEvent::Change => {
                    this.is_too_long = false;
                    cx.notify();
                }
                InputEvent::PressEnter {
                    secondary: true, ..
                } => this.send(window, cx),
                _ => {}
            });
        Self {
            session,
            device_id,
            input,
            is_too_long: false,
            _subscription: subscription,
        }
    }

    fn send(&mut self, window: &mut Window, cx: &mut Context<Self>) {
        let text = self.input.read(cx).value().trim().to_owned();
        self.is_too_long = text.len() > MAX_TEXT_BYTES;
        if text.is_empty() || self.is_too_long {
            window.focus(&self.input.focus_handle(cx), cx);
            cx.notify();
            return;
        }
        let device_id = self.device_id.clone();
        self.session
            .update(cx, |session, cx| session.send_text(device_id, text, cx));
        window.close_dialog(cx);
    }
}

impl Render for ComposePanel {
    fn render(&mut self, _: &mut Window, cx: &mut Context<Self>) -> impl IntoElement {
        let hint = if self.is_too_long {
            parts::supporting("Текст слишком длинный. Отправьте его файлом", cx)
                .text_color(cx.theme().danger)
        } else {
            let shortcut = if cfg!(target_os = "macos") {
                "Cmd+Enter"
            } else {
                "Ctrl+Enter"
            };
            parts::supporting(format!("{shortcut}, чтобы отправить"), cx)
        };
        v_flex()
            .gap_4()
            .child(
                Textarea::new(&self.input)
                    .aria_label("Текст для отправки")
                    .h(around_text(FIELD_HEIGHT, cx)),
            )
            .child(
                h_flex()
                    .flex_wrap()
                    .gap_3()
                    .justify_between()
                    .child(hint.text_size(text(13.)))
                    .child(spring_button("send-text", 40., |button| {
                        button
                            .primary()
                            .px_5()
                            .label("Отправить")
                            .on_click(cx.listener(|this, _, window, cx| this.send(window, cx)))
                    })),
            )
    }
}
