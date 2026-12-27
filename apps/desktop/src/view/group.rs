use gpui_kit::assets::IconName;
use gpui_kit::component::{ActiveTheme, Icon, h_flex};
use gpui_kit::prelude::*;
use gpui_kit::{
    App, Div, ElementId, FontWeight, MouseButton, SharedString, Stateful, Window, relative,
};

use crate::motion;
use crate::scale::{around_text, ui};

const HEIGHT: f32 = 40.;
const GAP: f32 = 3.;
const INNER_CORNER: f32 = 8.;
const RESTING_PADDING: f32 = 14.;
const EMPHASIZED_PADDING: f32 = 4.;

#[derive(Clone, Copy, PartialEq, Eq)]
pub enum Tone {
    Quiet,
    Soft,
    Strong,
}

pub struct GroupButton {
    pub id: ElementId,
    pub label: SharedString,
    pub icon: Option<IconName>,
    pub shows_label: bool,
    pub tone: Tone,
    pub is_selected: bool,
}

pub fn group(id: &'static str, cx: &App) -> Stateful<Div> {
    h_flex().id(id).flex_wrap().gap(ui(GAP, cx))
}

pub fn connected(
    buttons: Vec<GroupButton>,
    window: &mut Window,
    cx: &mut App,
) -> Vec<Stateful<Div>> {
    let last = buttons.len().saturating_sub(1);
    buttons
        .into_iter()
        .enumerate()
        .map(|(index, button)| button.render(index == 0, index == last, window, cx))
        .collect()
}

impl GroupButton {
    fn render(
        self,
        is_first: bool,
        is_last: bool,
        window: &mut Window,
        cx: &mut App,
    ) -> Stateful<Div> {
        let pressed = window.use_keyed_state(motion::child(&self.id, "pressed"), cx, |_, _| false);
        let is_emphasized = self.is_selected || *pressed.read(cx);
        let on = |is_on: bool| f32::from(u8::from(is_on));
        let mut follow = |name, target, spring| {
            motion::follow(motion::child(&self.id, name), target, spring, window, cx)
        };
        let shape = follow("shape", on(is_emphasized), motion::SPATIAL_FAST);
        let tint = follow("tint", on(self.tone == Tone::Strong), motion::EFFECTS);

        let height = around_text(HEIGHT, cx);
        let (inner, full) = (ui(INNER_CORNER, cx), height / 2.);
        let joint = (inner + (full - inner) * shape).clamp(inner, full);
        let side = |is_outer: bool| if is_outer { full } else { joint };

        let theme = cx.theme();
        let (hover, ring) = (theme.list_hover, theme.ring);
        let (rest, on_rest) = if self.tone == Tone::Soft {
            (theme.secondary, theme.secondary_foreground)
        } else {
            (theme.muted, theme.foreground)
        };
        let background = motion::mix(rest, theme.primary, tint);
        let foreground = motion::mix(on_rest, theme.primary_foreground, tint);
        let set_pressed = move |is_pressed: bool| {
            let pressed = pressed.clone();
            move |cx: &mut App| {
                pressed.update(cx, |pressed, cx| {
                    if *pressed != is_pressed {
                        *pressed = is_pressed;
                        cx.notify();
                    }
                });
            }
        };
        let (press, release, cancel) = (set_pressed(true), set_pressed(false), set_pressed(false));
        h_flex()
            .id(self.id)
            .aria_label(self.label.clone())
            .tab_index(0)
            .cursor_pointer()
            .flex_shrink_0()
            .h(height)
            .px(ui(RESTING_PADDING + EMPHASIZED_PADDING * shape, cx))
            .gap(ui(8., cx))
            .rounded_l(side(is_first))
            .rounded_r(side(is_last))
            .border_2()
            .border_color(background)
            .bg(background)
            .text_color(foreground)
            .font_weight(FontWeight::SEMIBOLD)
            .line_height(relative(1.2))
            .focus_visible(move |style| style.border_color(ring))
            .when(self.tone == Tone::Quiet, |button| {
                button.hover(move |style| style.bg(hover).border_color(hover))
            })
            .when(self.tone != Tone::Quiet, |button| {
                button.hover(|style| style.opacity(0.92))
            })
            .on_mouse_down(MouseButton::Left, move |_, _, cx| press(cx))
            .capture_any_mouse_up(move |_, _, cx| release(cx))
            .on_mouse_up_out(MouseButton::Left, move |_, _, cx| cancel(cx))
            .children(
                self.icon
                    .map(|icon| Icon::new(icon).size(ui(18., cx)).text_color(foreground)),
            )
            .when(self.shows_label, |button| button.child(self.label))
    }
}
