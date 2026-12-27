use std::ops::Range;

use gpui_kit::assets::IconName;
use gpui_kit::component::tooltip::Tooltip;
use gpui_kit::component::{ActiveTheme, Icon, h_flex, v_flex};
use gpui_kit::prelude::*;
use gpui_kit::{
    AnyElement, Context, Div, FontWeight, MouseButton, Role, SharedString, Stateful, Window, div,
    px, relative,
};
use hopline_core::{Transfer, TransferDirection, TransferState};

use super::density::Density;
use super::parts::{self, stable_key};
use super::tint::Tint;
use super::wave::WavyProgress;
use super::{Shell, search};
use crate::scale::{around_text, text, ui};
use crate::{format, motion};

const ROW_HEIGHT: f32 = 44.;
const ENTER_TRAVEL: f32 = 18.;
const LIST_TRAVEL: f32 = 48.;
const SETTLED: f32 = 0.98;
const SIZE_WIDTH: f32 = 84.;
const ACTION_WIDTH: f32 = 44.;
const DEVICE_FRACTION: f32 = 0.22;
const UNMEASURED_ROWS: usize = 24;
const OVERSCAN_ROWS: usize = 3;

impl Shell {
    pub(super) fn transfer_table(&self, window: &mut Window, cx: &mut Context<Self>) -> Div {
        let (id, travel) = match self.tab {
            TransferDirection::Outgoing => ("outgoing-list", -LIST_TRAVEL),
            TransferDirection::Incoming => ("incoming-list", LIST_TRAVEL),
        };
        let slid = motion::presence(id, true, motion::SPATIAL, window, cx);
        v_flex()
            .relative()
            .left(ui(travel * (1. - slid), cx))
            .opacity(slid.clamp(0., 1.))
            .flex_1()
            .min_h_0()
            .child(self.table_content(slid < SETTLED, window, cx))
    }

    fn table_content(
        &self,
        is_sliding: bool,
        window: &mut Window,
        cx: &mut Context<Self>,
    ) -> AnyElement {
        let transfers = self.visible_transfers(cx);
        let broadcast = self.listed_broadcast(cx);
        if transfers.is_empty() && broadcast.is_none() {
            return self.empty_table(cx);
        }
        let row_height = around_text(ROW_HEIGHT, cx);
        let shown = self.rows_in_view(transfers.len(), row_height.into());
        let first = shown.start;
        let rows: Vec<_> = transfers[shown]
            .iter()
            .enumerate()
            .map(|(offset, transfer)| {
                self.transfer_row(first + offset, transfer, is_sliding, window, cx)
            })
            .collect();
        v_flex()
            .id("transfers")
            .role(Role::Table)
            .aria_label("Передачи")
            .flex_1()
            .min_h_0()
            .child(table_header(self.tab, self.density, cx))
            .children(broadcast.map(|broadcast| self.broadcast_row(&broadcast, cx)))
            .child(
                div()
                    .id("transfer-rows")
                    .flex_1()
                    .min_h_0()
                    .overflow_y_scroll()
                    .track_scroll(&self.rows_scroll)
                    .child(
                        div()
                            .relative()
                            .w_full()
                            .h(row_height * transfers.len() as f32)
                            .children(rows),
                    ),
            )
            .into_any_element()
    }

    pub(super) fn transfers_in<'a>(
        &'a self,
        tab: TransferDirection,
        cx: &'a Context<Self>,
    ) -> impl Iterator<Item = &'a Transfer> {
        let transfers = &self.session.read(cx).snapshot.transfers;
        transfers
            .iter()
            .filter(move |transfer| transfer.direction == tab)
            .filter(|transfer| self.selected.is_none() || transfer.peer_id == self.selected)
    }

    fn visible_transfers(&self, cx: &Context<Self>) -> Vec<Transfer> {
        let query = self.search_query(cx);
        self.transfers_in(self.tab, cx)
            .filter(|transfer| search::matches(transfer, &query))
            .cloned()
            .collect()
    }

    fn rows_in_view(&self, count: usize, row_height: f32) -> Range<usize> {
        let viewport = f32::from(self.rows_scroll.bounds().size.height);
        let scrolled = -f32::from(self.rows_scroll.offset().y);
        let capacity = if viewport > 0. {
            (viewport / row_height) as usize + 2 * OVERSCAN_ROWS
        } else {
            UNMEASURED_ROWS
        };
        let start = ((scrolled / row_height) as usize)
            .saturating_sub(OVERSCAN_ROWS)
            .min(count.saturating_sub(capacity));
        start..(start + capacity).min(count)
    }

    fn transfer_row(
        &self,
        index: usize,
        transfer: &Transfer,
        is_sliding: bool,
        window: &mut Window,
        cx: &mut Context<Self>,
    ) -> Stateful<Div> {
        let key = stable_key(&transfer.id);
        let slot = index as f32 * f32::from(around_text(ROW_HEIGHT, cx));
        let spring = motion::in_pixels(motion::SPATIAL);
        let top = motion::follow(("row-top", key), slot, spring, window, cx);
        let entered = motion::presence(("row-enter", key), true, motion::SPATIAL, window, cx);
        let entered = if is_sliding { 1. } else { entered };
        let hover = cx.theme().list_hover;
        let opened = transfer.id.clone();
        let name = search::title(transfer, &self.search_query(cx));
        let peer = format::peer(transfer);
        table_row(("transfer", key), cx)
            .aria_label(format!("{name}, {peer}"))
            .absolute()
            .top(px(top) + ui(ENTER_TRAVEL * (1. - entered), cx))
            .opacity(entered.clamp(0., 1.))
            .border_b_1()
            .border_color(cx.theme().border)
            .cursor_pointer()
            .tab_index(0)
            .hover(move |row| row.bg(hover))
            .focus_visible(move |row| row.bg(hover))
            .on_click(cx.listener(move |this, _, window, cx| {
                this.open_transfer(opened.clone(), window, cx);
            }))
            .child(
                name_cell()
                    .gap(ui(10., cx))
                    .child(cell_icon(parts::transfer_icon(transfer), cx))
                    .child(
                        div()
                            .min_w_0()
                            .truncate()
                            .font_weight(FontWeight::SEMIBOLD)
                            .child(name),
                    ),
            )
            .when(self.density.shows_device(), |row| {
                row.child(device_cell().child(div().min_w_0().truncate().child(peer)))
            })
            .when(self.density.shows_size(), |row| {
                row.child(size_cell(cx).child(format::bytes(transfer.total_bytes)))
            })
            .child(self.status_cell(key, transfer, cx))
            .child(
                action_cell(cx)
                    .on_mouse_down(MouseButton::Left, |_, _, cx| cx.stop_propagation())
                    .children(self.transfer_action(key, transfer, cx)),
            )
    }

    fn status_cell(&self, key: u64, transfer: &Transfer, cx: &mut Context<Self>) -> Stateful<Div> {
        let status = format::status(transfer);
        let color = match transfer.state {
            TransferState::Transferring => cx.theme().foreground,
            TransferState::Failed | TransferState::Declined => cx.theme().danger,
            _ => cx.theme().muted_foreground,
        };
        let is_transferring = transfer.state == TransferState::Transferring;
        let error = transfer.error.clone().map(SharedString::from);
        v_flex()
            .id(("status", key))
            .role(Role::Cell)
            .flex_shrink_0()
            .w(around_text(self.density.status_width(), cx))
            .pl_4()
            .pr_2()
            .text_color(color)
            .child(div().truncate().child(status))
            .when(is_transferring, |cell| {
                cell.text_size(text(13.))
                    .font_weight(FontWeight::SEMIBOLD)
                    .child(WavyProgress::new(
                        ("progress", key),
                        format::progress(transfer),
                        Tint::of(transfer.direction, cx),
                    ))
            })
            .when_some(error, |cell, error| {
                cell.tooltip(move |window, cx| Tooltip::new(error.clone()).build(window, cx))
            })
    }
}

fn table_header(tab: TransferDirection, density: Density, cx: &Context<Shell>) -> Stateful<Div> {
    let device = match tab {
        TransferDirection::Outgoing => "Кому",
        TransferDirection::Incoming => "От кого",
    };
    table_row("transfer-header", cx)
        .h(around_text(34., cx))
        .border_b_1()
        .border_color(cx.theme().border)
        .child(name_cell().child(parts::label("Имя", cx)))
        .when(density.shows_device(), |row| {
            row.child(device_cell().child(parts::label(device, cx)))
        })
        .when(density.shows_size(), |row| {
            row.child(size_cell(cx).child(parts::label("Размер", cx)))
        })
        .child(
            div()
                .flex_shrink_0()
                .w(around_text(density.status_width(), cx))
                .pl_4()
                .child(parts::label("Состояние", cx)),
        )
        .child(action_cell(cx))
}

pub(super) fn table_row(id: impl Into<gpui_kit::ElementId>, cx: &Context<Shell>) -> Stateful<Div> {
    h_flex()
        .id(id)
        .role(Role::Row)
        .flex_shrink_0()
        .w_full()
        .h(around_text(ROW_HEIGHT, cx))
        .pl_5()
        .pr_3()
}

pub(super) fn name_cell() -> Div {
    h_flex().flex_1().min_w_0().pr_2()
}

pub(super) fn device_cell() -> Div {
    h_flex().flex_shrink_0().w(relative(DEVICE_FRACTION)).pr_2()
}

pub(super) fn size_cell(cx: &Context<Shell>) -> Div {
    h_flex()
        .flex_shrink_0()
        .w(around_text(SIZE_WIDTH, cx))
        .justify_end()
        .whitespace_nowrap()
}

pub(super) fn action_cell(cx: &Context<Shell>) -> Div {
    h_flex()
        .flex_shrink_0()
        .w(ui(ACTION_WIDTH, cx))
        .justify_end()
}

pub(super) fn cell_icon(icon: IconName, cx: &Context<Shell>) -> Icon {
    Icon::new(icon)
        .size(ui(17., cx))
        .text_color(cx.theme().muted_foreground)
}
