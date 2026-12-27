use gpui_kit::assets::IconName;
use gpui_kit::component::button::{Button, ButtonVariants};
use gpui_kit::component::{h_flex, v_flex};
use gpui_kit::prelude::*;
use gpui_kit::{Context, Div};
use hopline_core::{Invite, PairRequest};

use super::devices::stable_key;
use super::{Shell, parts};
use crate::format;

impl Shell {
    pub(super) fn incoming(&self, cx: &mut Context<Self>) -> Option<Div> {
        let snapshot = &self.session.read(cx).snapshot;
        let (requests, invites) = (snapshot.pair_requests.clone(), snapshot.invites.clone());
        if requests.is_empty() && invites.is_empty() {
            return None;
        }
        let requests: Vec<_> = requests
            .into_iter()
            .map(|request| self.pair_request_card(request, cx))
            .collect();
        let invites: Vec<_> = invites
            .into_iter()
            .map(|invite| self.invite_card(invite, cx))
            .collect();
        Some(v_flex().gap_2().children(requests).children(invites))
    }

    fn pair_request_card(&self, request: PairRequest, cx: &mut Context<Self>) -> Div {
        let key = stable_key(&request.device_id);
        let (accepted, declined) = (request.device_id.clone(), request.device_id);
        parts::card(cx).child(
            h_flex()
                .gap_4()
                .child(parts::badge(IconName::Plus, true, cx))
                .child(parts::heading(
                    format!("{} хочет подключиться", request.name),
                    format!("Сверьте код на обоих экранах: {}", request.code),
                    cx,
                ))
                .child(Button::new(("decline-pair", key)).label("Нет").on_click(
                    cx.listener(move |this, _, _, cx| this.decline_pairing(declined.clone(), cx)),
                ))
                .child(
                    Button::new(("accept-pair", key))
                        .primary()
                        .label("Код совпадает")
                        .on_click(
                            cx.listener(move |this, _, _, cx| this.pair(accepted.clone(), cx)),
                        ),
                ),
        )
    }

    fn invite_card(&self, invite: Invite, cx: &mut Context<Self>) -> Div {
        let key = stable_key(&invite.id);
        let detail = format!(
            "{} · {}",
            format::files(invite.file_count as usize),
            format::bytes(invite.total_bytes)
        );
        let title = match invite.file_names.as_slice() {
            [] => format!("{} отправляет файлы", invite.sender),
            names => format!("{}: {}", invite.sender, format::title(names)),
        };
        let (accepted, declined) = (invite.id.clone(), invite.id);
        parts::card(cx).child(
            h_flex()
                .gap_4()
                .child(parts::badge(IconName::ArrowDown, true, cx))
                .child(parts::heading(title, detail, cx))
                .child(
                    Button::new(("decline", key))
                        .label("Отклонить")
                        .on_click(cx.listener(move |this, _, _, cx| {
                            this.answer_invite(declined.clone(), false, cx)
                        })),
                )
                .child(
                    Button::new(("accept", key))
                        .primary()
                        .label("Принять")
                        .on_click(cx.listener(move |this, _, _, cx| {
                            this.answer_invite(accepted.clone(), true, cx)
                        })),
                ),
        )
    }

    fn answer_invite(&mut self, id: String, is_accepted: bool, cx: &mut Context<Self>) {
        self.session.update(cx, |session, cx| {
            session.run(
                move |node| async move {
                    if is_accepted {
                        node.accept_invite(&id).await.map(drop)
                    } else {
                        node.decline_invite(&id).await
                    }
                },
                |_, _, _| {},
                cx,
            );
        });
    }

    fn decline_pairing(&mut self, device_id: String, cx: &mut Context<Self>) {
        self.session.update(cx, |session, cx| {
            session.run(
                move |node| async move { node.decline_pairing(&device_id).await },
                |_, _, _| {},
                cx,
            );
        });
    }
}
