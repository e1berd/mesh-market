use gpui_kit::assets::IconName;
use gpui_kit::component::button::ButtonVariants;
use gpui_kit::component::{ActiveTheme, h_flex, v_flex};
use gpui_kit::prelude::*;
use gpui_kit::{Context, Div, ElementId, FontWeight, Window, div};
use hopline_core::{Broadcast, TransferDirection};

use super::button::spring_button;
use super::code_card::CodeCard;
use super::shape::ShapeBadge;
use super::tint::Tint;
use super::waves::BroadcastWaves;
use super::{Shell, parts, transfer_files};
use crate::scale::{text, ui};
use crate::{format, motion};

const CODE_SIDE: f32 = 340.;
const DETAILS_WIDTH: f32 = 260.;
const MAX_WIDTH: f32 = 900.;
const EMBLEM_SIDE: f32 = 72.;
const SECONDS_PER_TURN: f32 = 14.;
const POP_TRAVEL: f32 = 10.;

impl Shell {
    pub(super) fn running_broadcast(
        &self,
        broadcast: &Broadcast,
        window: &mut Window,
        cx: &mut Context<Self>,
    ) -> Div {
        let files = format!(
            "{}, {}",
            format::files(broadcast.file_names.len()),
            format::bytes(broadcast.total_bytes)
        );
        let stage = if broadcast.code.is_some() {
            "Идёт, пока открыт Hopline"
        } else {
            "Готовим код"
        };
        let sent = Tint::of(TransferDirection::Outgoing, cx);
        let live = Tint::of(TransferDirection::Incoming, cx);
        h_flex()
            .w_full()
            .max_w(ui(MAX_WIDTH, cx))
            .flex_wrap()
            .items_center()
            .justify_center()
            .gap(ui(28., cx))
            .child(BroadcastWaves::around(CodeCard::new(
                "broadcast-code",
                broadcast.code.clone(),
                CODE_SIDE,
            )))
            .child(
                v_flex()
                    .flex_grow(1.)
                    .flex_shrink(1.)
                    .flex_basis(ui(DETAILS_WIDTH, cx))
                    .min_w_0()
                    .gap(ui(16., cx))
                    .child(
                        h_flex()
                            .gap(ui(16., cx))
                            .child(ShapeBadge {
                                id: "running-broadcast-badge",
                                icon: IconName::Cast,
                                side: EMBLEM_SIDE,
                                fill: sent.strong,
                                ink: sent.on_strong,
                                seconds_per_turn: Some(SECONDS_PER_TURN),
                            })
                            .child(
                                v_flex()
                                    .flex_1()
                                    .min_w_0()
                                    .child(parts::title("Раздаём всем", 30.))
                                    .child(parts::supporting(stage, cx)),
                            ),
                    )
                    .child(
                        h_flex()
                            .gap(ui(8., cx))
                            .child(counter("скачали", broadcast.downloads, sent, window, cx))
                            .child(counter("качают сейчас", broadcast.active, live, window, cx)),
                    )
                    .child(div().font_weight(FontWeight::BOLD).child(files))
                    .child(transfer_files::names(0, &broadcast.file_names, window, cx))
                    .child(
                        h_flex().child(spring_button("stop-broadcast", 44., |button| {
                            button
                                .secondary()
                                .px_5()
                                .label("Остановить раздачу")
                                .on_click(cx.listener(|this, _, _, cx| this.stop_broadcast(cx)))
                        })),
                    ),
            )
    }
}

fn counter(
    label: &'static str,
    value: u32,
    tint: Tint,
    window: &mut Window,
    cx: &mut Context<Shell>,
) -> Div {
    let id = ElementId::from((label, value as usize));
    let settled = motion::presence(id, true, motion::SPATIAL_FAST, window, cx);
    v_flex()
        .flex_1()
        .min_w_0()
        .px(ui(18., cx))
        .py(ui(14., cx))
        .rounded(ui(cx.theme().radius_lg.into(), cx))
        .bg(tint.container)
        .text_color(tint.on_container)
        .child(
            parts::title(value.to_string(), 34.)
                .relative()
                .top(ui(POP_TRAVEL * (1. - settled), cx)),
        )
        .child(
            div()
                .truncate()
                .text_size(text(13.))
                .font_weight(FontWeight::SEMIBOLD)
                .child(label),
        )
}
