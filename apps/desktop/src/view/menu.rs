use std::rc::Rc;

use gpui_kit::assets::IconName;
use gpui_kit::component::{ActiveTheme, Icon, h_flex, v_flex};
use gpui_kit::prelude::*;
use gpui_kit::{
    Anchor, App, Bounds, Context, Div, FocusHandle, FontWeight, Hsla, KeyDownEvent, Pixels, Role,
    SharedString, Stateful, WeakFocusHandle, Window, anchored, deferred, div, point,
};

use super::Shell;
use crate::motion;
use crate::scale::{around_text, ui};

const WIDTH: f32 = 272.;
const ITEM_HEIGHT: f32 = 44.;
const PADDING: f32 = 6.;
const OFFSET: f32 = 6.;
const CORNER: f32 = 20.;
const ITEM_CORNER: f32 = 14.;
const ITEM_TRAVEL: f32 = 14.;
const STAGGER: f32 = 0.22;

type Action = Rc<dyn Fn(&mut Shell, &mut Window, &mut Context<Shell>)>;

#[derive(Clone)]
pub struct MenuItem {
    pub icon: IconName,
    pub label: SharedString,
    pub is_checked: bool,
    pub is_destructive: bool,
    pub action: Action,
}

pub struct Menu {
    items: Vec<MenuItem>,
    anchor: Bounds<Pixels>,
    highlighted: Option<usize>,
    is_open: bool,
    focus: FocusHandle,
    previous_focus: Option<WeakFocusHandle>,
}

impl Menu {
    pub fn new(cx: &mut App) -> Self {
        Self {
            items: Vec::new(),
            anchor: Bounds::default(),
            highlighted: None,
            is_open: false,
            focus: cx.focus_handle(),
            previous_focus: None,
        }
    }

    pub fn is_open(&self) -> bool {
        self.is_open
    }

    fn step(&mut self, forward: bool) {
        let count = self.items.len();
        if count == 0 {
            return;
        }
        self.highlighted = Some(match (self.highlighted, forward) {
            (None, true) => 0,
            (None, false) => count - 1,
            (Some(index), true) => (index + 1) % count,
            (Some(index), false) => (index + count - 1) % count,
        });
    }
}

impl Shell {
    pub(super) fn open_menu(
        &mut self,
        items: Vec<MenuItem>,
        anchor: Bounds<Pixels>,
        window: &mut Window,
        cx: &mut Context<Self>,
    ) {
        self.menu.previous_focus = window.focused(cx).map(|focus| focus.downgrade());
        self.menu.items = items;
        self.menu.anchor = anchor;
        self.menu.highlighted = None;
        self.menu.is_open = true;
        window.focus(&self.menu.focus.clone(), cx);
        cx.notify();
    }

    fn close_menu(&mut self, window: &mut Window, cx: &mut Context<Self>) {
        self.menu.is_open = false;
        match self.menu.previous_focus.take().and_then(|it| it.upgrade()) {
            Some(previous) => window.focus(&previous, cx),
            None => window.blur(cx),
        }
        cx.notify();
    }

    fn choose(&mut self, index: usize, window: &mut Window, cx: &mut Context<Self>) {
        let Some(item) = self.menu.items.get(index).cloned() else {
            return;
        };
        self.close_menu(window, cx);
        (item.action)(self, window, cx);
    }

    fn menu_key(&mut self, event: &KeyDownEvent, window: &mut Window, cx: &mut Context<Self>) {
        match event.keystroke.key.as_str() {
            "escape" | "tab" => self.close_menu(window, cx),
            "down" => self.menu.step(true),
            "up" => self.menu.step(false),
            "enter" | "space" => {
                if let Some(index) = self.menu.highlighted {
                    self.choose(index, window, cx);
                }
            }
            _ => return,
        }
        cx.stop_propagation();
        cx.notify();
    }

    pub(super) fn menu_layer(
        &self,
        window: &mut Window,
        cx: &mut Context<Self>,
    ) -> Option<impl IntoElement + use<>> {
        let is_open = self.menu.is_open;
        let spring = if is_open {
            motion::SPATIAL_FAST
        } else {
            motion::EFFECTS
        };
        let target = f32::from(u8::from(is_open));
        let progress = motion::follow("menu", target, spring, window, cx).max(0.);
        if progress <= 0. && !is_open {
            return None;
        }

        let items = self.menu.items.iter().enumerate();
        let rows: Vec<_> = items
            .map(|(index, item)| self.menu_row(index, item, item_progress(progress, index), cx))
            .collect();
        let padding = ui(PADDING, cx);
        let height = around_text(ITEM_HEIGHT, cx) * self.menu.items.len() as f32 + padding * 2.;
        let theme = cx.theme();
        let panel = div()
            .id("menu")
            .role(Role::Menu)
            .track_focus(&self.menu.focus)
            .on_key_down(cx.listener(Self::menu_key))
            .occlude()
            .w(around_text(WIDTH, cx))
            .h(height * progress)
            .overflow_hidden()
            .rounded(ui(CORNER, cx))
            .bg(theme.popover)
            .text_color(theme.popover_foreground)
            .shadow_lg()
            .opacity((progress * 2.).min(1.))
            .child(v_flex().p(padding).children(rows));
        let corner = point(
            self.menu.anchor.right(),
            self.menu.anchor.bottom() + ui(OFFSET, cx),
        );
        Some(
            deferred(
                div()
                    .id("menu-backdrop")
                    .absolute()
                    .inset_0()
                    .when(is_open, |backdrop| {
                        backdrop
                            .occlude()
                            .on_click(cx.listener(|this, _, window, cx| {
                                this.close_menu(window, cx);
                            }))
                    })
                    .child(
                        anchored()
                            .anchor(Anchor::TopRight)
                            .position(corner)
                            .snap_to_window_with_margin(ui(8., cx))
                            .child(panel),
                    ),
            )
            .with_priority(1),
        )
    }

    fn menu_row(
        &self,
        index: usize,
        item: &MenuItem,
        progress: f32,
        cx: &mut Context<Self>,
    ) -> Stateful<Div> {
        let theme = cx.theme();
        let is_highlighted = self.menu.highlighted == Some(index);
        let color: Hsla = if item.is_destructive {
            theme.danger
        } else {
            theme.popover_foreground
        };
        h_flex()
            .id(("menu-item", index))
            .role(Role::MenuItem)
            .aria_label(item.label.clone())
            .relative()
            .top(ui(-ITEM_TRAVEL * (1. - progress), cx))
            .opacity(progress.clamp(0., 1.))
            .flex_shrink_0()
            .h(around_text(ITEM_HEIGHT, cx))
            .px(ui(12., cx))
            .gap(ui(12., cx))
            .rounded(ui(ITEM_CORNER, cx))
            .text_color(color)
            .when(is_highlighted, |row| row.bg(theme.list_hover))
            .on_hover(cx.listener(move |this, is_over: &bool, _, cx| {
                if *is_over {
                    this.menu.highlighted = Some(index);
                } else if this.menu.highlighted == Some(index) {
                    this.menu.highlighted = None;
                }
                cx.notify();
            }))
            .on_click(cx.listener(move |this, _, window, cx| {
                cx.stop_propagation();
                this.choose(index, window, cx);
            }))
            .child(Icon::new(item.icon).size(ui(19., cx)).text_color(color))
            .child(
                div()
                    .flex_1()
                    .truncate()
                    .font_weight(FontWeight::MEDIUM)
                    .child(item.label.clone()),
            )
            .when(item.is_checked, |row| {
                row.child(
                    Icon::new(IconName::Check)
                        .size(ui(19., cx))
                        .text_color(theme.primary),
                )
            })
    }
}

fn item_progress(progress: f32, index: usize) -> f32 {
    let delay = STAGGER * index as f32;
    ((progress - delay) / (1. - delay).max(STAGGER)).max(0.)
}
