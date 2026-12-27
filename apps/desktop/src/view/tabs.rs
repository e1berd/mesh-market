use std::cell::Cell;
use std::rc::Rc;

use gpui_kit::component::{ActiveTheme, h_flex};
use gpui_kit::prelude::*;
use gpui_kit::{Bounds, Context, Div, FontWeight, Pixels, Role, Stateful, Window, canvas, div, px};
use hopline_core::TransferDirection;

use super::Shell;
use crate::motion;
use crate::scale::{around_text, text, ui};

const HEIGHT: f32 = 46.;
const UNDERLINE: f32 = 4.;
const TABS: [(TransferDirection, &str, &str); 2] = [
    (TransferDirection::Outgoing, "outgoing-tab", "Отправленные"),
    (TransferDirection::Incoming, "incoming-tab", "Полученные"),
];

#[derive(Clone, Copy, Default, PartialEq)]
struct Edges {
    left: f32,
    right: f32,
}

#[derive(Clone, Default)]
pub struct TabLayout {
    origin: Rc<Cell<f32>>,
    edges: [Rc<Cell<Edges>>; 2],
}

impl TabLayout {
    fn record(&self, tab: TransferDirection, bounds: Bounds<Pixels>, window: &mut Window) {
        let left = f32::from(bounds.origin.x) - self.origin.get();
        let measured = Edges {
            left,
            right: left + f32::from(bounds.size.width),
        };
        if self.edges[index_of(tab)].replace(measured) != measured {
            window.request_animation_frame();
        }
    }
}

impl Shell {
    pub(super) fn show_tab(&mut self, tab: TransferDirection, cx: &mut Context<Self>) {
        self.tab = tab;
        self.rows_scroll.scroll_to_top_of_item(0);
        cx.notify();
    }

    pub(super) fn tab_row(&self, window: &mut Window, cx: &mut Context<Self>) -> Div {
        let tabs = TABS.map(|tab| self.tab_button(tab, window, cx));
        let origin = self.tab_layout.origin.clone();
        h_flex()
            .flex_shrink_0()
            .h(around_text(HEIGHT, cx))
            .pl_2()
            .pr_4()
            .gap_4()
            .justify_between()
            .border_b_1()
            .border_color(cx.theme().border)
            .child(
                h_flex()
                    .id("transfer-tabs")
                    .role(Role::TabList)
                    .aria_label("Передачи")
                    .relative()
                    .h_full()
                    .flex_shrink_0()
                    .child(measured(move |bounds, _| {
                        origin.set(bounds.origin.x.into())
                    }))
                    .children(tabs)
                    .children(self.underline(window, cx)),
            )
            .children(self.search_field(cx))
    }

    fn underline(&self, window: &mut Window, cx: &mut Context<Self>) -> Option<Div> {
        let target = self.tab_layout.edges[index_of(self.tab)].get();
        if target.right <= target.left {
            return None;
        }
        let (left_spring, right_spring) = match self.tab {
            TransferDirection::Outgoing => (motion::SPATIAL, motion::SPATIAL_SLOW),
            TransferDirection::Incoming => (motion::SPATIAL_SLOW, motion::SPATIAL),
        };
        let mut edge =
            |id, target, spring| motion::follow(id, target, motion::in_pixels(spring), window, cx);
        let left = edge("underline-left", target.left, left_spring);
        let right = edge("underline-right", target.right, right_spring);
        Some(
            div()
                .absolute()
                .bottom_0()
                .left(px(left))
                .w(px((right - left).max(0.)))
                .h(ui(UNDERLINE, cx))
                .rounded_t(ui(UNDERLINE, cx))
                .bg(cx.theme().primary),
        )
    }

    fn tab_button(
        &self,
        (tab, id, label): (TransferDirection, &'static str, &'static str),
        window: &mut Window,
        cx: &mut Context<Self>,
    ) -> Stateful<Div> {
        let is_selected = self.tab == tab;
        let layout = self.tab_layout.clone();
        let count = self.transfers_in(tab, cx).count();
        let selected = f32::from(u8::from(is_selected));
        let tint = motion::follow(
            motion::child(&id.into(), "tint"),
            selected,
            motion::EFFECTS,
            window,
            cx,
        );
        let theme = cx.theme();
        let (hover, ring) = (theme.list_hover, theme.ring);
        let ink = motion::mix(theme.muted_foreground, theme.primary, tint);
        h_flex()
            .id(id)
            .role(Role::Tab)
            .aria_label(format!("{label}, {count}"))
            .aria_selected(is_selected)
            .tab_index(0)
            .h_full()
            .px_3()
            .cursor_pointer()
            .rounded_t(ui(12., cx))
            .hover(move |style| style.bg(hover))
            .border_2()
            .border_color(gpui_kit::transparent_black())
            .focus_visible(move |style| style.border_color(ring))
            .on_click(cx.listener(move |this, _, _, cx| this.show_tab(tab, cx)))
            .child(
                h_flex()
                    .relative()
                    .h_full()
                    .gap(ui(8., cx))
                    .text_color(ink)
                    .text_size(text(15.))
                    .font_weight(FontWeight::BOLD)
                    .child(label)
                    .when(count > 0, |tab| {
                        tab.child(div().text_size(text(13.)).child(count.to_string()))
                    })
                    .child(measured(move |bounds, window| {
                        layout.record(tab, bounds, window)
                    })),
            )
    }
}

fn index_of(tab: TransferDirection) -> usize {
    usize::from(tab == TransferDirection::Incoming)
}

fn measured(record: impl Fn(Bounds<Pixels>, &mut Window) + 'static) -> impl IntoElement {
    canvas(
        move |bounds, window, _| record(bounds, window),
        |_, (), _, _| {},
    )
    .absolute()
    .inset_0()
}
