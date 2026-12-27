use gpui_kit::component::button::ButtonVariants;
use gpui_kit::component::dialog::{Dialog, DialogEntrance};
use gpui_kit::component::input::{Input, InputState};
use gpui_kit::component::{ActiveTheme, WindowExt, h_flex, v_flex};
use gpui_kit::prelude::*;
use gpui_kit::{
    App, Bounds, ClipboardItem, Context, Div, Entity, FontWeight, SharedString, Subscription,
    Window, black, canvas, div, fill, point, size, white,
};
use hopline_core::{NearbyDevice, PairOutcome};
use qrcode::{Color, QrCode};

use super::button::spring_button;
use super::{Shell, parts};
use crate::motion;
use crate::scale::{around_text, text, ui};
use crate::session::{Notice, Session};

const QR_SIDE: f32 = 196.;
const CONTENT_TRAVEL: f32 = 24.;

struct PairingPanel {
    session: Entity<Session>,
    code_input: Entity<InputState>,
    is_copied: bool,
    _subscriptions: [Subscription; 2],
}

impl Shell {
    pub(super) fn open_pairing(&mut self, window: &mut Window, cx: &mut Context<Self>) {
        let session = self.session.clone();
        session.update(cx, |session, cx| {
            session.run(
                |node| async move { node.open_pairing().await },
                |session, code, _| session.pairing_code = Some(code),
                cx,
            );
        });
        let panel = cx.new(|cx| PairingPanel::new(session, window, cx));
        window.open_dialog(cx, move |dialog, window, cx| {
            let content = rising("pairing-panel", window, cx).child(panel.clone());
            surface(dialog, "Новое устройство", 560., window, cx).child(content)
        });
    }

    pub(super) fn request_pairing(
        &mut self,
        device: &NearbyDevice,
        window: &mut Window,
        cx: &mut Context<Self>,
    ) {
        self.pair(device.id.clone(), cx);
        let (name, code) = (device.name.clone(), device.code.clone());
        let dialog = window.open_dialog(cx, move |dialog, window, cx| {
            let content = rising("pairing-code", window, cx)
                .child(format!(
                    "Подтвердите сопряжение на «{name}», если там такой же код."
                ))
                .child(code_plate(code.clone(), cx));
            surface(dialog, "Сверьте код", 440., window, cx).child(content)
        });
        self.awaited_pairing = Some((device.id.clone(), dialog));
    }

    pub(super) fn finish_pairing(&mut self, window: &mut Window, cx: &mut Context<Self>) {
        let Some((device_id, dialog)) = self.awaited_pairing.clone() else {
            return;
        };
        let devices = &self.session.read(cx).snapshot.devices;
        if devices.iter().any(|device| device.id == device_id) {
            self.awaited_pairing = None;
            window.close_dialog_by_id(dialog, cx);
            self.select(Some(device_id), cx);
        }
    }

    pub(super) fn pair(&mut self, device_id: String, cx: &mut Context<Self>) {
        self.session.update(cx, |session, cx| {
            session.run(
                move |node| async move { node.pair_nearby(&device_id).await },
                |_, outcome, cx| match outcome {
                    PairOutcome::Requested => {}
                    PairOutcome::Paired => {
                        cx.emit(Notice::Success("Устройство сопряжено".into()));
                    }
                    PairOutcome::Unreachable => {
                        cx.emit(Notice::Failure("Устройство не отвечает".into()));
                    }
                },
                cx,
            );
        });
    }
}

impl PairingPanel {
    fn new(session: Entity<Session>, window: &mut Window, cx: &mut Context<Self>) -> Self {
        let code_input = cx.new(|cx| InputState::new(window, cx));
        let subscriptions = [
            cx.observe(&session, |_, _, cx| cx.notify()),
            cx.on_release(|panel: &mut Self, cx| {
                panel.session.update(cx, |session, cx| {
                    session.pairing_code = None;
                    session.run(
                        |node| async move {
                            node.close_pairing().await;
                            Ok(())
                        },
                        |_, _, _| {},
                        cx,
                    );
                });
            }),
        ];
        Self {
            session,
            code_input,
            is_copied: false,
            _subscriptions: subscriptions,
        }
    }

    fn join(&mut self, window: &mut Window, cx: &mut Context<Self>) {
        let code = self.code_input.read(cx).value().trim().to_string();
        if code.is_empty() {
            self.code_input
                .update(cx, |input, cx| input.focus(window, cx));
            return;
        }
        self.session.update(cx, |session, cx| {
            session.run(
                move |node| async move { node.join(&code).await },
                |_, _, cx| cx.emit(Notice::Success("Устройство сопряжено".into())),
                cx,
            );
        });
        window.close_dialog(cx);
    }

    fn copy(&mut self, cx: &mut Context<Self>) {
        if let Some(code) = self.session.read(cx).pairing_code.clone() {
            cx.write_to_clipboard(ClipboardItem::new_string(code));
            self.is_copied = true;
            cx.notify();
        }
    }
}

impl Render for PairingPanel {
    fn render(&mut self, _: &mut Window, cx: &mut Context<Self>) -> impl IntoElement {
        let code = self.session.read(cx).pairing_code.clone();
        let copy_label = if self.is_copied {
            "Код скопирован"
        } else {
            "Скопировать мой код"
        };
        v_flex()
            .gap_5()
            .child(
                h_flex()
                    .gap_6()
                    .items_start()
                    .child(qr_plate(code.as_deref(), cx))
                    .child(
                        v_flex()
                            .flex_1()
                            .min_w_0()
                            .gap_3()
                            .child(instruction(
                                "Телефон",
                                "Нажмите в Hopline «Добавить» и наведите камеру на код.",
                            ))
                            .child(instruction("Компьютер", "Введите код с его экрана."))
                            .child(
                                Input::new(&self.code_input)
                                    .aria_label("Код другого устройства")
                                    .h(around_text(40., cx)),
                            )
                            .child(
                                parts::supporting("Код действует 5 минут", cx).text_size(text(13.)),
                            ),
                    ),
            )
            .child(
                h_flex()
                    .flex_wrap()
                    .justify_end()
                    .gap_2()
                    .child(spring_button("copy-code", 40., |button| {
                        button
                            .secondary()
                            .px_4()
                            .label(copy_label)
                            .on_click(cx.listener(|this, _, _, cx| this.copy(cx)))
                    }))
                    .child(spring_button("join", 40., |button| {
                        button
                            .primary()
                            .px_5()
                            .label("Подключиться")
                            .on_click(cx.listener(|this, _, window, cx| this.join(window, cx)))
                    })),
            )
    }
}

pub(super) fn surface(
    dialog: Dialog,
    title: &'static str,
    width: f32,
    window: &Window,
    cx: &App,
) -> Dialog {
    dialog
        .title(parts::title(title, 20.))
        .entrance(DialogEntrance::FadeSlide)
        .centered()
        .w(around_text(width, cx).min(window.viewport_size().width - ui(32., cx)))
        .rounded(ui(28., cx))
        .p_6()
}

pub(super) fn rising(id: &'static str, window: &mut Window, cx: &mut App) -> Div {
    let risen = motion::presence(id, true, motion::SPATIAL_FAST, window, cx);
    div().relative().top(ui(CONTENT_TRAVEL * (1. - risen), cx))
}

fn instruction(device: &'static str, action: &'static str) -> Div {
    v_flex()
        .child(div().font_weight(FontWeight::BOLD).child(device))
        .child(action)
}

fn code_plate(code: impl Into<SharedString>, cx: &App) -> Div {
    parts::title(code, 26.)
        .mt_4()
        .p_4()
        .rounded(ui(16., cx))
        .bg(cx.theme().accent)
        .text_color(cx.theme().accent_foreground)
        .text_center()
}

fn qr_plate(code: Option<&str>, cx: &App) -> Div {
    div()
        .size(ui(QR_SIDE, cx))
        .flex_shrink_0()
        .p(ui(14., cx))
        .rounded(ui(16., cx))
        .bg(white())
        .children(code.and_then(qr_code))
}

fn qr_code(text: &str) -> Option<impl IntoElement + use<>> {
    let code = QrCode::new(text).ok()?;
    let width = code.width();
    let modules = code.to_colors();
    Some(
        canvas(
            |_, _, _| {},
            move |bounds, _, window, _| {
                let side = bounds.size.width / width as f32;
                let dark = (modules.iter().enumerate()).filter(|(_, color)| **color == Color::Dark);
                for (index, _) in dark {
                    let (row, column) = (index / width, index % width);
                    let origin = bounds.origin + point(side * column as f32, side * row as f32);
                    window.paint_quad(fill(Bounds::new(origin, size(side, side)), black()));
                }
            },
        )
        .size_full(),
    )
}
