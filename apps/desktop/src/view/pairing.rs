use gpui_kit::assets::IconName;
use gpui_kit::component::button::{Button, ButtonVariants};
use gpui_kit::component::clipboard::Clipboard;
use gpui_kit::component::input::Input;
use gpui_kit::component::{ActiveTheme, Disableable, h_flex, v_flex};
use gpui_kit::prelude::*;
use gpui_kit::{Bounds, Context, Div, black, canvas, div, fill, point, px, size, white};
use hopline_core::{NearbyDevice, PairOutcome};
use qrcode::{Color, QrCode};

use super::devices::stable_key;
use super::{Shell, parts};
use crate::session::Notice;

const QR_SIDE: f32 = 184.;

impl Shell {
    pub(super) fn pairing_toggle(&self, cx: &mut Context<Self>) -> Button {
        let label = if self.is_pairing_open {
            "Закрыть"
        } else {
            "Добавить устройство"
        };
        Button::new("pairing-toggle")
            .label(label)
            .on_click(cx.listener(|this, _, _, cx| this.toggle_pairing(cx)))
    }

    fn toggle_pairing(&mut self, cx: &mut Context<Self>) {
        self.is_pairing_open = !self.is_pairing_open;
        let is_open = self.is_pairing_open;
        self.session.update(cx, |session, cx| {
            session.run(
                move |node| async move {
                    if is_open {
                        return node.open_pairing().await.map(Some);
                    }
                    node.close_pairing().await;
                    Ok(None)
                },
                |session, code, _| session.pairing_code = code,
                cx,
            );
        });
        cx.notify();
    }

    pub(super) fn pairing_card(&self, cx: &mut Context<Self>) -> impl IntoElement + use<> {
        let code = self.session.read(cx).pairing_code.clone();
        parts::card(cx).child(
            h_flex()
                .gap_5()
                .items_start()
                .children(code.as_deref().and_then(qr_code))
                .child(
                    v_flex()
                        .flex_1()
                        .min_w_0()
                        .gap_3()
                        .child(parts::heading(
                            "Сканируйте код телефоном",
                            "Код действует 5 минут",
                            cx,
                        ))
                        .children(code.map(|code| {
                            h_flex()
                                .gap_2()
                                .child(
                                    div()
                                        .flex_1()
                                        .min_w_0()
                                        .truncate()
                                        .text_sm()
                                        .text_color(cx.theme().muted_foreground)
                                        .child(code.clone()),
                                )
                                .child(Clipboard::new("copy-code").value(code))
                        }))
                        .child(Input::new(&self.code_input))
                        .child(
                            Button::new("join")
                                .primary()
                                .label("Подключиться по коду")
                                .on_click(cx.listener(|this, _, _, cx| this.join(cx))),
                        ),
                ),
        )
    }

    fn join(&mut self, cx: &mut Context<Self>) {
        let code = self.code_input.read(cx).value().to_string();
        self.session.update(cx, |session, cx| {
            session.run(
                move |node| async move { node.join(&code).await },
                |_, _, cx| cx.emit(Notice::Success("Устройство сопряжено".into())),
                cx,
            );
        });
    }

    pub(super) fn nearby(&self, devices: &[NearbyDevice], cx: &mut Context<Self>) -> Option<Div> {
        if devices.is_empty() {
            return None;
        }
        let cards: Vec<_> = devices
            .iter()
            .map(|device| self.nearby_card(device, cx).into_any_element())
            .collect();
        Some(parts::section("Рядом", cx).children(cards))
    }

    fn nearby_card(&self, device: &NearbyDevice, cx: &mut Context<Self>) -> Div {
        let id = device.id.clone();
        let label = if device.requested {
            "Ждём ответа"
        } else {
            "Сопрячь"
        };
        parts::card(cx).child(
            h_flex()
                .gap_4()
                .child(parts::badge(parts::device_icon(device.kind), false, cx))
                .child(parts::heading(
                    device.name.clone(),
                    format!("Проверочный код {}", device.code),
                    cx,
                ))
                .child(
                    Button::new(("pair", stable_key(&id)))
                        .icon(IconName::Plus)
                        .label(label)
                        .disabled(device.requested)
                        .on_click(cx.listener(move |this, _, _, cx| this.pair(id.clone(), cx))),
                ),
        )
    }

    pub(super) fn pair(&mut self, device_id: String, cx: &mut Context<Self>) {
        self.session.update(cx, |session, cx| {
            session.run(
                move |node| async move { node.pair_nearby(&device_id).await },
                |_, outcome, cx| {
                    cx.emit(match outcome {
                        PairOutcome::Requested => Notice::Success("Запрос отправлен".into()),
                        PairOutcome::Paired => Notice::Success("Устройство сопряжено".into()),
                        PairOutcome::Unreachable => {
                            Notice::Failure("Устройство не отвечает".into())
                        }
                    });
                },
                cx,
            );
        });
    }
}

fn qr_code(text: &str) -> Option<Div> {
    let code = QrCode::new(text).ok()?;
    let width = code.width();
    let modules = code.to_colors();
    let drawing = canvas(
        |_, _, _| {},
        move |bounds, _, window, _| {
            let side = bounds.size.width / width as f32;
            for (index, _) in modules
                .iter()
                .enumerate()
                .filter(|(_, color)| **color == Color::Dark)
            {
                let (row, column) = (index / width, index % width);
                let origin = bounds.origin + point(side * column as f32, side * row as f32);
                window.paint_quad(fill(Bounds::new(origin, size(side, side)), black()));
            }
        },
    )
    .size_full();
    Some(
        div()
            .size(px(QR_SIDE))
            .flex_shrink_0()
            .p_3()
            .rounded(px(16.))
            .bg(white())
            .child(drawing),
    )
}
