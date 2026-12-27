use gpui_kit::component::button::Button;
use gpui_kit::prelude::*;
use gpui_kit::{App, ElementId, FontWeight, MouseButton, Window, div, px};

use crate::motion;
use crate::scale::{around_text, ui};

const PRESSED_RADIUS: f32 = 9.;

#[derive(IntoElement)]
pub struct SpringButton {
    id: ElementId,
    height: f32,
    is_square: bool,
    is_stretched: bool,
    button: Button,
}

impl SpringButton {
    pub fn stretched(mut self) -> Self {
        self.is_stretched = true;
        self
    }

    pub fn square(mut self) -> Self {
        self.is_square = true;
        self
    }
}

pub fn spring_button(
    id: impl Into<ElementId>,
    height: f32,
    build: impl FnOnce(Button) -> Button,
) -> SpringButton {
    let id = id.into();
    let button = build(Button::new(id.clone()).font_weight(FontWeight::SEMIBOLD));
    SpringButton {
        id,
        height,
        is_square: false,
        is_stretched: false,
        button,
    }
}

impl RenderOnce for SpringButton {
    fn render(self, window: &mut Window, cx: &mut App) -> impl IntoElement {
        let pressed = window.use_keyed_state(motion::child(&self.id, "pressed"), cx, |_, _| false);
        let height = around_text(self.height, cx);
        let resting_radius = f32::from(height) / 2.;
        let target = if *pressed.read(cx) {
            f32::from(ui(PRESSED_RADIUS, cx))
        } else {
            resting_radius
        };
        let radius = motion::follow(
            motion::child(&self.id, "radius"),
            target,
            motion::in_pixels(motion::SPATIAL_FAST),
            window,
            cx,
        );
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
        div()
            .flex_shrink_0()
            .when(self.is_stretched, |slot| slot.flex_grow(1.))
            .capture_any_mouse_down(move |_, _, cx| press(cx))
            .capture_any_mouse_up(move |_, _, cx| release(cx))
            .on_mouse_up_out(MouseButton::Left, move |_, _, cx| cancel(cx))
            .child(
                self.button
                    .h(height)
                    .when(self.is_stretched, |button| button.w_full())
                    .when(self.is_square, |button| button.w(height))
                    .rounded(px(radius.clamp(0., resting_radius))),
            )
    }
}
