use std::path::PathBuf;

use anyhow::anyhow;
use gpui_kit::assets::IconName;
use gpui_kit::component::button::ButtonVariants;
use gpui_kit::component::input::{Input, InputEvent};
use gpui_kit::component::{ActiveTheme, Icon, h_flex, v_flex};
use gpui_kit::prelude::*;
use gpui_kit::{Context, Div, Focusable, FontWeight, Stateful, Window, div};
use hopline_core::TransferDirection;

use super::actions::Pick;
use super::button::spring_button;
use super::shape::ShapeBadge;
use super::sidebar::{OVERVIEW_HEIGHT, badge, row};
use super::{Page, Shell, parts};
use crate::motion;
use crate::scale::{around_text, text, ui};

const CARD_CORNER: f32 = 28.;
const MAX_WIDTH: f32 = 760.;
const BADGE_SIDE: f32 = 132.;
const ENTER_TRAVEL: f32 = 28.;

impl Shell {
    pub(super) fn open_broadcast(&mut self, cx: &mut Context<Self>) {
        self.page = Page::Broadcast;
        self.opened_transfer = None;
        cx.notify();
    }

    pub(super) fn broadcast_nav(&self, is_running: bool, cx: &mut Context<Self>) -> Stateful<Div> {
        let is_selected = self.page == Page::Broadcast;
        row(
            "broadcast-nav".into(),
            "Раздача по коду".into(),
            is_selected,
            cx,
        )
        .h(around_text(OVERVIEW_HEIGHT, cx))
        .px_3()
        .gap_3()
        .on_click(cx.listener(|this, _, _, cx| this.open_broadcast(cx)))
        .child(Icon::new(IconName::Cast).size(ui(18., cx)))
        .child(
            div()
                .flex_1()
                .min_w_0()
                .truncate()
                .font_weight(FontWeight::SEMIBOLD)
                .child("Раздача по коду"),
        )
        .when(is_running, |row| row.child(badge(1)))
    }

    pub(super) fn broadcast(&mut self, paths: Vec<PathBuf>, cx: &mut Context<Self>) {
        if self.session.read(cx).snapshot.broadcast.is_none() {
            self.session.update(cx, |session, cx| {
                session.run(
                    move |node| async move { node.start_broadcast(paths).await },
                    |_, _, _| {},
                    cx,
                );
            });
        }
        self.open_broadcast(cx);
    }

    pub(super) fn stop_broadcast(&mut self, cx: &mut Context<Self>) {
        self.session.update(cx, |session, cx| {
            session.run(
                move |node| async move {
                    node.stop_broadcast().await;
                    Ok(())
                },
                |_, (), _| {},
                cx,
            );
        });
    }

    fn receive_by_code(&mut self, window: &mut Window, cx: &mut Context<Self>) {
        let code = self.code_input.read(cx).value().trim().to_owned();
        if code.is_empty() {
            window.focus(&self.code_input.focus_handle(cx), cx);
            return;
        }
        self.code_input
            .update(cx, |input, cx| input.set_value("", window, cx));
        self.session.update(cx, |session, cx| {
            session.run(
                move |node| async move {
                    let received = node.receive_by_code(&code).await;
                    received.map_err(|_| anyhow!("Код не подошёл. Скопируйте его целиком"))
                },
                |_, _, _| {},
                cx,
            );
        });
        self.select(None, cx);
        self.show_tab(TransferDirection::Incoming, cx);
    }

    pub(super) fn handle_code_event(
        &mut self,
        event: &InputEvent,
        window: &mut Window,
        cx: &mut Context<Self>,
    ) {
        if matches!(event, InputEvent::PressEnter { .. }) {
            self.receive_by_code(window, cx);
        }
    }

    pub(super) fn broadcast_page(
        &self,
        window: &mut Window,
        cx: &mut Context<Self>,
    ) -> Stateful<Div> {
        let broadcast = self.session.read(cx).snapshot.broadcast.clone();
        let content = match &broadcast {
            Some(broadcast) => self.running_broadcast(broadcast, window, cx),
            None => self.new_broadcast(window, cx),
        };
        v_flex()
            .id("broadcast")
            .flex_1()
            .min_h_0()
            .overflow_y_scroll()
            .p(ui(20., cx))
            .gap(ui(20., cx))
            .child(parts::title("Раздача по коду", 22.))
            .child(
                v_flex()
                    .flex_grow(1.)
                    .flex_shrink_0()
                    .items_center()
                    .justify_center()
                    .pb(ui(20., cx))
                    .child(content),
            )
    }

    fn new_broadcast(&self, window: &mut Window, cx: &mut Context<Self>) -> Div {
        let entered = motion::presence("broadcast-enter", true, motion::SPATIAL, window, cx);
        v_flex()
            .relative()
            .top(ui(ENTER_TRAVEL * (1. - entered), cx))
            .opacity(entered.clamp(0., 1.))
            .w_full()
            .max_w(around_text(MAX_WIDTH, cx))
            .gap(ui(12., cx))
            .child(start_card(cx))
            .child(self.receive_card(cx))
    }

    fn receive_card(&self, cx: &mut Context<Self>) -> Div {
        let height = around_text(44., cx);
        v_flex()
            .p(ui(24., cx))
            .gap(ui(14., cx))
            .rounded(ui(CARD_CORNER, cx))
            .bg(cx.theme().muted)
            .child(parts::title("Получить по коду", 18.))
            .child(
                h_flex()
                    .gap_2()
                    .child(
                        h_flex()
                            .flex_1()
                            .min_w_0()
                            .h(height)
                            .px_2()
                            .rounded(height / 2.)
                            .bg(cx.theme().background)
                            .child(
                                Input::new(&self.code_input)
                                    .aria_label("Код раздачи")
                                    .appearance(false),
                            ),
                    )
                    .child(spring_button("receive-by-code", 44., |button| {
                        button.info().px_5().label("Получить").on_click(cx.listener(
                            |this, _, window, cx| {
                                this.receive_by_code(window, cx);
                            },
                        ))
                    })),
            )
    }
}

fn start_card(cx: &mut Context<Shell>) -> Div {
    let theme = cx.theme();
    let ink = theme.accent_foreground;
    let emblem = ShapeBadge {
        id: "broadcast-badge",
        icon: IconName::Cast,
        side: BADGE_SIDE,
        fill: theme.primary,
        ink: theme.primary_foreground,
        seconds_per_turn: None,
    };
    h_flex()
        .flex_wrap()
        .p(ui(28., cx))
        .gap(ui(28., cx))
        .rounded(ui(CARD_CORNER, cx))
        .bg(theme.accent)
        .text_color(ink)
        .child(emblem)
        .child(
            v_flex()
                .flex_grow(1.)
                .flex_shrink(1.)
                .flex_basis(ui(280., cx))
                .min_w_0()
                .gap(ui(8., cx))
                .child(parts::title("Раздать файлы всем", 28.))
                .child(
                    div().text_size(text(15.)).child(
                        "Покажите код или отправьте его в чат. Скачает любой, у кого он есть",
                    ),
                )
                .child(
                    h_flex()
                        .pt_3()
                        .gap_2()
                        .flex_wrap()
                        .child(spring_button("broadcast-files", 48., |button| {
                            button
                                .primary()
                                .px_6()
                                .label("Выбрать файлы")
                                .on_click(cx.listener(|this, _, _, cx| {
                                    this.pick_and_broadcast(Pick::Files, cx);
                                }))
                        }))
                        .child(spring_button("broadcast-folder", 48., |button| {
                            button
                                .ghost()
                                .px_5()
                                .text_color(ink)
                                .label("Папку")
                                .on_click(cx.listener(|this, _, _, cx| {
                                    this.pick_and_broadcast(Pick::Folders, cx);
                                }))
                        })),
                ),
        )
}
