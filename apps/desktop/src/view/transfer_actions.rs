use std::path::{Path, PathBuf};

use gpui_kit::assets::IconName;
use gpui_kit::component::button::{Button, ButtonVariants};
use gpui_kit::prelude::*;
use gpui_kit::{ClipboardItem, Context};
use hopline_core::{Transfer, TransferDirection, TransferState};

use super::Shell;
use super::actions::Pick;
use super::button::{SpringButton, spring_button};
use crate::session::Notice;

const ACTION_HEIGHT: f32 = 44.;

impl Shell {
    pub(super) fn transfer_action(
        &self,
        key: u64,
        transfer: &Transfer,
        cx: &mut Context<Self>,
    ) -> Option<SpringButton> {
        let action = |icon, label: &'static str| {
            move |button: Button| {
                button
                    .ghost()
                    .icon(icon)
                    .tooltip(label)
                    .accessibility_label(label)
            }
        };
        if !transfer.state.is_finished() {
            let id = transfer.id.clone();
            return Some(
                spring_button(("cancel", key), 32., |button| {
                    action(IconName::X, "Отменить")(button)
                        .on_click(cx.listener(move |this, _, _, cx| this.cancel(id.clone(), cx)))
                })
                .square(),
            );
        }
        if let Some(text) = transfer.text.clone() {
            return Some(
                spring_button(("copy", key), 32., |button| {
                    action(IconName::Copy, "Скопировать текст")(button)
                        .on_click(cx.listener(move |this, _, _, cx| this.copy_text(&text, cx)))
                })
                .square(),
            );
        }
        if let Some(saved) = transfer.saved_paths.first().cloned() {
            return Some(
                spring_button(("reveal", key), 32., |button| {
                    action(IconName::Folder, "Показать в папке")(button)
                        .on_click(move |_, _, cx| cx.reveal_path(Path::new(&saved)))
                })
                .square(),
            );
        }
        let device_id = transfer.peer_id.clone()?;
        let paths = self.session.read(cx).paths_to_resend(transfer)?;
        Some(spring_button(("resend", key), 32., |button| {
            action(IconName::RotateCw, "Отправить ещё раз")(button).on_click(
                cx.listener(move |this, _, _, cx| this.send(device_id.clone(), paths.clone(), cx)),
            )
        }))
    }

    pub(super) fn transfer_actions(
        &self,
        transfer: &Transfer,
        cx: &mut Context<Self>,
    ) -> Vec<SpringButton> {
        if !transfer.state.is_finished() {
            let id = transfer.id.clone();
            return vec![page_button("page-cancel", |button| {
                button
                    .secondary()
                    .label("Отменить")
                    .on_click(cx.listener(move |this, _, _, cx| this.cancel(id.clone(), cx)))
            })];
        }
        let mut actions = vec![page_button("page-done", |button| {
            button
                .secondary()
                .label("Готово")
                .on_click(cx.listener(|this, _, _, cx| this.close_transfer(cx)))
        })];
        if transfer.is_text {
            actions.extend(self.text_action(transfer, cx));
        } else if let Some(saved) = transfer.saved_paths.first().map(PathBuf::from) {
            actions.push(page_button("page-reveal", |button| {
                button
                    .info()
                    .icon(IconName::Folder)
                    .label("Открыть папку")
                    .on_click(move |_, _, cx| cx.reveal_path(Path::new(&saved)))
            }));
        } else if transfer.direction == TransferDirection::Outgoing
            && let Some(device_id) = transfer.peer_id.clone()
        {
            let paths = self.session.read(cx).paths_to_resend(transfer);
            let is_repeat = transfer.state != TransferState::Completed && paths.is_some();
            let label = if is_repeat {
                "Повторить"
            } else {
                "Отправить ещё"
            };
            actions.push(page_button("page-send", |button| {
                button
                    .primary()
                    .label(label)
                    .on_click(cx.listener(move |this, _, _, cx| {
                        match paths.clone().filter(|_| is_repeat) {
                            Some(paths) => this.send(device_id.clone(), paths, cx),
                            None => this.pick_and_send(device_id.clone(), Pick::Files, cx),
                        }
                    }))
            }));
        }
        actions
    }

    fn text_action(&self, transfer: &Transfer, cx: &mut Context<Self>) -> Option<SpringButton> {
        let text = transfer.text.clone()?;
        let retry_to = transfer
            .peer_id
            .clone()
            .filter(|_| transfer.state != TransferState::Completed);
        Some(page_button("page-text", |button| match retry_to {
            Some(device_id) => {
                button
                    .primary()
                    .label("Повторить")
                    .on_click(cx.listener(move |this, _, _, cx| {
                        this.session.update(cx, |session, cx| {
                            session.send_text(device_id.clone(), text.clone(), cx)
                        });
                        this.close_transfer(cx);
                    }))
            }
            None if transfer.direction == TransferDirection::Incoming => button
                .info()
                .icon(IconName::Copy)
                .label("Скопировать")
                .on_click(cx.listener(move |this, _, _, cx| this.copy_text(&text, cx))),
            None => button
                .primary()
                .icon(IconName::Copy)
                .label("Скопировать")
                .on_click(cx.listener(move |this, _, _, cx| this.copy_text(&text, cx))),
        }))
    }

    fn copy_text(&self, text: &str, cx: &mut Context<Self>) {
        cx.write_to_clipboard(ClipboardItem::new_string(text.to_owned()));
        self.session.update(cx, |_, cx| {
            cx.emit(Notice::Success("Текст скопирован".into()));
        });
    }
}

fn page_button(id: &'static str, build: impl FnOnce(Button) -> Button) -> SpringButton {
    spring_button(id, ACTION_HEIGHT, |button| build(button).px_5()).stretched()
}
