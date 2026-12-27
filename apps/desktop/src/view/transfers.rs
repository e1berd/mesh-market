use std::path::Path;

use gpui_kit::assets::IconName;
use gpui_kit::component::button::{Button, ButtonVariants};
use gpui_kit::component::progress::Progress;
use gpui_kit::component::{h_flex, v_flex};
use gpui_kit::prelude::*;
use gpui_kit::{Context, Div};
use hopline_core::{Transfer, TransferDirection, TransferState};

use super::devices::stable_key;
use super::{Shell, parts};
use crate::format;

impl Shell {
    pub(super) fn transfers_page(&self, cx: &mut Context<Self>) -> impl IntoElement + use<> {
        let transfers = self.session.read(cx).snapshot.transfers.clone();
        let page = v_flex().gap_6().child(parts::page_title("Передачи"));
        if transfers.is_empty() {
            return page.child(parts::empty(
                IconName::ArrowUpDown,
                "Здесь появятся передачи",
                "Отправьте файл на сопряжённое устройство",
                cx,
            ));
        }
        let cards: Vec<_> = transfers
            .into_iter()
            .map(|transfer| self.transfer_card(transfer, cx))
            .collect();
        page.child(v_flex().gap_2().children(cards))
    }

    fn transfer_card(&self, transfer: Transfer, cx: &mut Context<Self>) -> Div {
        let key = stable_key(&transfer.id);
        let icon = match transfer.direction {
            TransferDirection::Outgoing => IconName::ArrowUp,
            TransferDirection::Incoming => IconName::ArrowDown,
        };
        let detail = format!("{} · {}", transfer.peer, format::status(&transfer));
        let is_transferring = transfer.state == TransferState::Transferring;
        parts::card(cx)
            .child(
                h_flex()
                    .gap_4()
                    .child(parts::badge(icon, is_transferring, cx))
                    .child(parts::heading(
                        format::title(&transfer.file_names),
                        detail,
                        cx,
                    ))
                    .children(self.transfer_action(&transfer, cx)),
            )
            .when(is_transferring, |card| {
                card.child(
                    Progress::new(("progress", key))
                        .value(format::percent(&transfer))
                        .accessibility_label("Ход передачи"),
                )
            })
    }

    fn transfer_action(&self, transfer: &Transfer, cx: &mut Context<Self>) -> Option<Button> {
        let key = stable_key(&transfer.id);
        if !transfer.state.is_finished() {
            let id = transfer.id.clone();
            return Some(
                Button::new(("cancel", key))
                    .ghost()
                    .label("Отменить")
                    .on_click(cx.listener(move |this, _, _, cx| this.cancel(id.clone(), cx))),
            );
        }
        let saved = transfer.saved_paths.first()?.clone();
        Some(
            Button::new(("reveal", key))
                .label("Показать")
                .on_click(move |_, _, cx| cx.reveal_path(Path::new(&saved))),
        )
    }

    fn cancel(&mut self, id: String, cx: &mut Context<Self>) {
        self.session.update(cx, |session, cx| {
            session.run(
                move |node| async move { node.cancel_transfer(&id).await },
                |_, _, _| {},
                cx,
            );
        });
    }
}
