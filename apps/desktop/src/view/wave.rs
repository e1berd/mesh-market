use std::f32::consts::TAU;

use gpui_kit::prelude::*;
use gpui_kit::{
    App, Bounds, ElementId, Hsla, PathBuilder, Pixels, Role, Window, canvas, div, fill, point, px,
    size,
};

use super::tint::Tint;
use crate::motion;
use crate::scale::ui;

const HEIGHT: f32 = 10.;
const STROKE: f32 = 3.;
const AMPLITUDE: f32 = 2.5;
const WAVELENGTH: f32 = 20.;
const GAP: f32 = 5.;
const TRAVELLED_WAVES: f32 = 24.;
const POINT_SPACING: f32 = 1.;
const FLAT_ENDS: f32 = 0.06;
const TRACK_TINT: f32 = 0.2;

#[derive(IntoElement)]
pub struct WavyProgress {
    id: ElementId,
    value: f32,
    tint: Tint,
}

impl WavyProgress {
    pub fn new(id: impl Into<ElementId>, value: f32, tint: Tint) -> Self {
        Self {
            id: id.into(),
            value,
            tint,
        }
    }
}

impl RenderOnce for WavyProgress {
    fn render(self, window: &mut Window, cx: &mut App) -> impl IntoElement {
        let value = motion::follow(
            motion::child(&self.id, "value"),
            self.value,
            motion::SPATIAL_SLOW,
            window,
            cx,
        )
        .clamp(0., 1.);
        let active = self.tint.strong;
        let track = motion::mix(self.tint.container, active, TRACK_TINT);
        div()
            .id(self.id)
            .role(Role::ProgressIndicator)
            .aria_label("Ход передачи")
            .aria_numeric_value(f64::from(self.value * 100.).round())
            .aria_min_numeric_value(0.)
            .aria_max_numeric_value(100.)
            .w_full()
            .h(ui(HEIGHT, cx))
            .child(
                canvas(
                    |_, _, _| {},
                    move |bounds, _, window, _| paint(bounds, value, active, track, window),
                )
                .size_full(),
            )
    }
}

fn paint(bounds: Bounds<Pixels>, value: f32, active: Hsla, track: Hsla, window: &mut Window) {
    let width = f32::from(bounds.size.width) - STROKE;
    let start = bounds.origin + point(px(STROKE / 2.), bounds.size.height / 2.);
    let reached = width * value;
    let amplitude = AMPLITUDE * (value.min(1. - value) / FLAT_ENDS).min(1.);
    let wave = |x: f32| {
        let phase = x / WAVELENGTH - value * TRAVELLED_WAVES;
        start + point(px(x), px(amplitude * (phase * TAU).sin()))
    };

    let track_start = if value > 0. { reached + GAP } else { 0. };
    if track_start < width {
        let origin = start + point(px(track_start - STROKE / 2.), px(-STROKE / 2.));
        let length = px(width - track_start + STROKE);
        window.paint_quad(
            fill(Bounds::new(origin, size(length, px(STROKE))), track).corner_radii(px(STROKE)),
        );
    }

    let mut path = PathBuilder::stroke(px(STROKE));
    path.move_to(wave(0.));
    for step in 1..=(reached / POINT_SPACING) as usize {
        path.line_to(wave(step as f32 * POINT_SPACING));
    }
    path.line_to(wave(reached));
    if reached > POINT_SPACING
        && let Ok(path) = path.build()
    {
        window.paint_path(path, active);
    }
    for end in [0., reached] {
        let origin = wave(end) - point(px(STROKE / 2.), px(STROKE / 2.));
        let cap = Bounds::new(origin, size(px(STROKE), px(STROKE)));
        window.paint_quad(fill(cap, active).corner_radii(px(STROKE / 2.)));
    }
}
