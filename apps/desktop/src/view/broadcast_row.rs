use gpui_kit::assets::IconName;
use gpui_kit::component::ActiveTheme;
use gpui_kit::component::button::ButtonVariants;
use gpui_kit::prelude::*;
use gpui_kit::{Context, Div, FontWeight, MouseButton, Role, Stateful, div};
use hopline_core::{Broadcast, TransferDirection};

use super::Shell;
use super::button::spring_button;
use super::table::{action_cell, cell_icon, device_cell, name_cell, size_cell, table_row};
use crate::format;
use crate::scale::{around_text, ui};

impl Shell {
    pub(super) fn listed_broadcast(&self, cx: &Context<Self>) -> Option<Broadcast> {
        if self.tab != TransferDirection::Outgoing || self.selected.is_some() {
            return None;
        }
        let query = self.search_query(cx);
        let broadcast = self.session.read(cx).snapshot.broadcast.as_ref()?;
        let mut names = broadcast.file_names.iter();
        let is_found = query.is_empty() || names.any(|name| name.to_lowercase().contains(&query));
        is_found.then(|| broadcast.clone())
    }

    pub(super) fn broadcast_row(
        &self,
        broadcast: &Broadcast,
        cx: &mut Context<Self>,
    ) -> Stateful<Div> {
        let hover = cx.theme().list_hover;
        let name = format::title(&broadcast.file_names);
        let status = format::broadcast_status(broadcast);
        table_row("broadcast-row", cx)
            .aria_label(format!("{name}, раздача по коду, {status}"))
            .border_b_1()
            .border_color(cx.theme().border)
            .cursor_pointer()
            .tab_index(0)
            .hover(move |row| row.bg(hover))
            .focus_visible(move |row| row.bg(hover))
            .on_click(cx.listener(|this, _, _, cx| this.open_broadcast(cx)))
            .child(
                name_cell()
                    .gap(ui(10., cx))
                    .child(cell_icon(IconName::Cast, cx).text_color(cx.theme().primary))
                    .child(
                        div()
                            .min_w_0()
                            .truncate()
                            .font_weight(FontWeight::SEMIBOLD)
                            .child(name),
                    ),
            )
            .when(self.density.shows_device(), |row| {
                row.child(device_cell().child("Все по коду"))
            })
            .when(self.density.shows_size(), |row| {
                row.child(size_cell(cx).child(format::bytes(broadcast.total_bytes)))
            })
            .child(
                div()
                    .id("broadcast-status")
                    .role(Role::Cell)
                    .flex_shrink_0()
                    .w(around_text(self.density.status_width(), cx))
                    .pl_4()
                    .pr_2()
                    .truncate()
                    .font_weight(FontWeight::SEMIBOLD)
                    .text_color(cx.theme().primary)
                    .child(status),
            )
            .child(
                action_cell(cx)
                    .on_mouse_down(MouseButton::Left, |_, _, cx| cx.stop_propagation())
                    .child(
                        spring_button("row-stop-broadcast", 32., |button| {
                            button
                                .ghost()
                                .icon(IconName::X)
                                .tooltip("Остановить раздачу")
                                .accessibility_label("Остановить раздачу")
                                .on_click(cx.listener(|this, _, _, cx| this.stop_broadcast(cx)))
                        })
                        .square(),
                    ),
            )
    }
}
