use gpui_kit::assets::IconName;
use gpui_kit::component::button::ButtonVariants;
use gpui_kit::component::{ActiveTheme, Icon, h_flex, v_flex};
use gpui_kit::prelude::*;
use gpui_kit::{AnyElement, Context, Div, FontWeight, KeyDownEvent, Window, div, relative};
use hopline_core::{Transfer, TransferState};

use super::button::{SpringButton, spring_button};
use super::hero::TransferHero;
use super::parts::{self, stable_key};
use super::tint::Tint;
use super::{PANE_CORNER, Shell, transfer_files};
use crate::scale::{around_text, text, ui};
use crate::{format, motion};

const DETAILS_WIDTH: f32 = 360.;
const ENTER_TRAVEL: f32 = 36.;

impl Shell {
    pub(super) fn open_transfer(
        &mut self,
        id: String,
        window: &mut Window,
        cx: &mut Context<Self>,
    ) {
        self.opened_transfer = Some(id);
        window.focus(&self.page_focus.clone(), cx);
        cx.notify();
    }

    pub(super) fn close_transfer(&mut self, cx: &mut Context<Self>) {
        self.opened_transfer = None;
        cx.notify();
    }

    pub(super) fn shown_transfer(&self, cx: &Context<Self>) -> Option<Transfer> {
        let id = self.opened_transfer.as_deref()?;
        let transfers = &self.session.read(cx).snapshot.transfers;
        transfers.iter().find(|transfer| transfer.id == id).cloned()
    }

    pub(super) fn transfer_page(
        &self,
        transfer: &Transfer,
        window: &mut Window,
        cx: &mut Context<Self>,
    ) -> AnyElement {
        let key = stable_key(&transfer.id);
        let is_done = transfer.state == TransferState::Completed;
        let target = f32::from(u8::from(is_done));
        let wash = motion::follow(("page-wash", key), target, motion::EFFECTS, window, cx);
        let entered = motion::presence(("page-enter", key), true, motion::SPATIAL, window, cx);
        let tint = Tint::of(transfer.direction, cx);
        let ink = if is_done {
            tint.on_container
        } else {
            cx.theme().foreground
        };
        div()
            .id(("transfer-page", key))
            .track_focus(&self.page_focus)
            .on_key_down(cx.listener(|this, event: &KeyDownEvent, _, cx| {
                if event.keystroke.key == "escape" {
                    this.close_transfer(cx);
                }
            }))
            .size_full()
            .flex()
            .flex_col()
            .overflow_y_scroll()
            .rounded(ui(PANE_CORNER, cx))
            .p_3()
            .bg(motion::mix(cx.theme().background, tint.container, wash))
            .text_color(ink)
            .child(h_flex().flex_shrink_0().child(back_button(cx)))
            .child(
                h_flex()
                    .relative()
                    .top(ui(ENTER_TRAVEL * (1. - entered), cx))
                    .opacity(entered.clamp(0., 1.))
                    .flex_grow(1.)
                    .flex_shrink_0()
                    .flex_wrap()
                    .justify_center()
                    .gap_x(ui(44., cx))
                    .gap_y(ui(20., cx))
                    .px_4()
                    .pb_6()
                    .child(TransferHero::new(key, transfer))
                    .child(self.transfer_details(transfer, window, cx)),
            )
            .into_any_element()
    }

    fn transfer_details(
        &self,
        transfer: &Transfer,
        window: &mut Window,
        cx: &mut Context<Self>,
    ) -> Div {
        let key = stable_key(&transfer.id);
        let phase = transfer.state as u64;
        let settled = motion::presence(
            (
                gpui_kit::ElementId::from(("page-phase", key)),
                phase.to_string(),
            ),
            true,
            motion::SPATIAL_FAST,
            window,
            cx,
        );
        let summary = format::summary(transfer);
        let supporting = if transfer.state == TransferState::Completed {
            Tint::of(transfer.direction, cx).on_container
        } else {
            cx.theme().muted_foreground
        };
        v_flex()
            .w(around_text(DETAILS_WIDTH, cx))
            .max_w(relative(1.))
            .gap(ui(18., cx))
            .child(
                v_flex()
                    .relative()
                    .left(ui(-14. * (1. - settled), cx))
                    .opacity(settled.clamp(0., 1.))
                    .child(parts::title(format::heading(transfer), 34.))
                    .child(
                        h_flex()
                            .gap_2()
                            .text_color(supporting)
                            .text_size(text(16.))
                            .font_weight(FontWeight::SEMIBOLD)
                            .child(Icon::new(self.peer_icon(transfer, cx)).size(ui(18., cx)))
                            .child(div().min_w_0().truncate().child(format::peer(transfer))),
                    ),
            )
            .child(
                v_flex()
                    .child(
                        div()
                            .text_size(text(18.))
                            .font_weight(FontWeight::BOLD)
                            .child(summary.lead),
                    )
                    .children(
                        summary
                            .detail
                            .map(|it| div().text_color(supporting).child(it)),
                    ),
            )
            .child(if transfer.is_text {
                transfer_files::text(transfer, cx)
            } else {
                transfer_files::list(transfer, window, cx)
            })
            .child(
                h_flex()
                    .flex_wrap()
                    .gap_2()
                    .children(self.transfer_actions(transfer, cx)),
            )
    }

    fn peer_icon(&self, transfer: &Transfer, cx: &Context<Self>) -> IconName {
        if transfer.is_by_code {
            return IconName::Cast;
        }
        let devices = &self.session.read(cx).snapshot.devices;
        let mut devices = devices.iter();
        let peer = devices.find(|device| Some(&device.id) == transfer.peer_id.as_ref());
        parts::device_icon(peer.map(|device| device.kind).unwrap_or_default())
    }
}

fn back_button(cx: &mut Context<Shell>) -> SpringButton {
    spring_button("page-back", 40., |button| {
        button
            .ghost()
            .icon(IconName::ArrowLeft)
            .label("К списку")
            .on_click(cx.listener(|this, _, _, cx| this.close_transfer(cx)))
    })
}
