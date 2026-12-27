use std::f32::consts::{FRAC_PI_2, TAU};

use gpui_kit::component::{ActiveTheme, Icon};
use gpui_kit::prelude::*;
use gpui_kit::{App, Bounds, ElementId, Hsla, PathBuilder, Pixels, Window, canvas, div, point};
use hopline_core::{Device, DeviceKind};

use super::parts;
use crate::motion;

const SIDE: f32 = 36.;
const OUTLINE_POINTS: usize = 144;
const COOKIE: Lobes = Lobes {
    count: 12.,
    depth: 0.05,
};
const CLOVER: Lobes = Lobes {
    count: 4.,
    depth: 0.09,
};
use crate::scale::ui;

#[derive(Clone, Copy)]
struct Lobes {
    count: f32,
    depth: f32,
}

#[derive(Clone, Copy)]
struct Outline {
    cookie: f32,
    clover: f32,
    rotation: f32,
}

#[derive(IntoElement)]
pub struct DeviceShape {
    id: ElementId,
    kind: DeviceKind,
    is_online: bool,
    is_selected: bool,
}

impl DeviceShape {
    pub fn new(key: u64, device: &Device, is_selected: bool) -> Self {
        Self {
            id: ("device-shape", key).into(),
            kind: device.kind,
            is_online: device.online,
            is_selected,
        }
    }
}

impl RenderOnce for DeviceShape {
    fn render(self, window: &mut Window, cx: &mut App) -> impl IntoElement {
        let mut follow = |name, is_on: bool, amount: f32, spring| {
            let target = if is_on { amount } else { 0. };
            motion::follow(motion::child(&self.id, name), target, spring, window, cx)
        };
        let is_phone = self.kind == DeviceKind::Phone;
        let outline = Outline {
            cookie: follow("cookie", self.is_online && is_phone, 1., motion::SPATIAL),
            clover: follow("clover", self.is_online && !is_phone, 1., motion::SPATIAL),
            rotation: follow(
                "rotation",
                self.is_selected,
                FRAC_PI_2,
                motion::SPATIAL_SLOW,
            ),
        };
        let online = follow("online", self.is_online, 1., motion::EFFECTS);
        let selected = follow("selected", self.is_selected, 1., motion::EFFECTS);

        let theme = cx.theme();
        let is_accented = self.is_online && self.is_selected;
        let accent = if is_accented { selected } else { 0. };
        let resting = motion::mix(theme.border, theme.secondary, online);
        let fill = motion::mix(resting, theme.primary, accent);
        let resting = motion::mix(theme.muted_foreground, theme.secondary_foreground, online);
        let foreground = motion::mix(resting, theme.primary_foreground, accent);
        div()
            .relative()
            .flex()
            .flex_shrink_0()
            .items_center()
            .justify_center()
            .size(ui(SIDE, cx))
            .child(
                canvas(
                    |_, _, _| {},
                    move |bounds, _, window, _| outline.paint(bounds, fill, window),
                )
                .absolute()
                .inset_0()
                .size_full(),
            )
            .child(
                Icon::new(parts::device_icon(self.kind))
                    .size(ui(18., cx))
                    .text_color(foreground),
            )
    }
}

impl Outline {
    fn radius_at(self, angle: f32) -> f32 {
        let ripple =
            |lobes: Lobes, weight: f32| weight * lobes.depth * ((lobes.count * angle).cos() - 1.);
        1. + ripple(COOKIE, self.cookie) + ripple(CLOVER, self.clover)
    }

    fn paint(self, bounds: Bounds<Pixels>, fill: Hsla, window: &mut Window) {
        let center = bounds.center();
        let radius = bounds.size.width / 2.;
        let mut path = PathBuilder::fill();
        for step in 0..OUTLINE_POINTS {
            let angle = TAU * step as f32 / OUTLINE_POINTS as f32;
            let distance = radius * self.radius_at(angle);
            let (sine, cosine) = (angle + self.rotation + TAU / 8.).sin_cos();
            let vertex = center + point(distance * cosine, distance * sine);
            if step == 0 {
                path.move_to(vertex);
            } else {
                path.line_to(vertex);
            }
        }
        path.close();
        if let Ok(path) = path.build() {
            window.paint_path(path, fill);
        }
    }
}
