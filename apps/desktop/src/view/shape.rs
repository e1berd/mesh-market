use std::f32::consts::{FRAC_PI_2, PI, TAU};
use std::ops::Range;

use gpui_kit::assets::IconName;
use gpui_kit::component::{ActiveTheme, Icon};
use gpui_kit::prelude::*;
use gpui_kit::{App, Bounds, ElementId, Hsla, PathBuilder, Pixels, Window, canvas, div, point};
use hopline_core::{Device, DeviceKind};

use super::parts;
use crate::motion;
use crate::palette::Scheme;
use crate::scale::ui;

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
const SUNNY: Lobes = Lobes {
    count: 8.,
    depth: 0.075,
};
const SWATCH_SIDE: f32 = 36.;
const SWATCH_BACKDROP: f32 = 44.;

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
        paint_sector(
            bounds,
            0.0..TAU,
            self.rotation + TAU / 8.,
            |angle| self.radius_at(angle),
            fill,
            window,
        );
    }
}

fn sunny(angle: f32) -> f32 {
    1. + SUNNY.depth * ((SUNNY.count * angle).cos() - 1.)
}

fn paint_sector(
    bounds: Bounds<Pixels>,
    range: Range<f32>,
    rotation: f32,
    radius_at: impl Fn(f32) -> f32,
    fill: Hsla,
    window: &mut Window,
) {
    let center = bounds.center();
    let radius = bounds.size.width / 2.;
    let turn = range.end - range.start;
    let steps = (OUTLINE_POINTS as f32 * turn / TAU).ceil() as usize;
    let mut path = PathBuilder::fill();
    path.move_to(center);
    for step in 0..=steps {
        let angle = range.start + turn * step as f32 / steps as f32;
        let distance = radius * radius_at(angle);
        let (sine, cosine) = (angle + rotation).sin_cos();
        path.line_to(center + point(distance * cosine, distance * sine));
    }
    path.close();
    if let Ok(path) = path.build() {
        window.paint_path(path, fill);
    }
}

#[derive(IntoElement)]
pub struct ShapeBadge {
    pub id: &'static str,
    pub icon: IconName,
    pub side: f32,
    pub fill: Hsla,
    pub ink: Hsla,
    pub seconds_per_turn: Option<f32>,
}

impl RenderOnce for ShapeBadge {
    fn render(self, window: &mut Window, cx: &mut App) -> impl IntoElement {
        let entered = motion::presence(self.id, true, motion::SPATIAL_SLOW, window, cx);
        let spin = self.seconds_per_turn.map_or(0., |period| {
            let seconds = motion::seconds(&self.id.into(), true, window, cx);
            (seconds / period).fract() * TAU
        });
        let rotation = entered * PI + spin;
        let fill = self.fill;
        div()
            .relative()
            .flex()
            .flex_shrink_0()
            .items_center()
            .justify_center()
            .size(ui(self.side, cx))
            .child(
                canvas(
                    |_, _, _| {},
                    move |bounds, _, window, _| {
                        paint_sector(bounds, 0.0..TAU, rotation, sunny, fill, window);
                    },
                )
                .absolute()
                .inset_0()
                .size_full(),
            )
            .child(
                Icon::new(self.icon)
                    .size(ui(self.side * 0.38, cx))
                    .text_color(self.ink),
            )
    }
}

#[derive(IntoElement)]
pub struct Swatch {
    pub id: &'static str,
    pub scheme: Scheme,
    pub is_selected: bool,
}

impl RenderOnce for Swatch {
    fn render(self, window: &mut Window, cx: &mut App) -> impl IntoElement {
        let target = f32::from(u8::from(self.is_selected));
        let selected = motion::follow(
            motion::child(&self.id.into(), "turn"),
            target,
            motion::SPATIAL,
            window,
            cx,
        );
        let is_dark = cx.theme().mode.is_dark();
        let color = |name| self.scheme.color(name, is_dark);
        let sectors = [
            (PI..TAU, color("primary.background")),
            (FRAC_PI_2..PI, color("accent.background")),
            (0.0..FRAC_PI_2, color("info.background")),
        ];
        let backdrop = cx.theme().background.opacity(selected.clamp(0., 1.));
        div()
            .flex()
            .flex_shrink_0()
            .items_center()
            .justify_center()
            .size(ui(SWATCH_BACKDROP, cx))
            .rounded_full()
            .bg(backdrop)
            .child(
                canvas(
                    |_, _, _| {},
                    move |bounds, _, window, _| {
                        for (range, fill) in sectors {
                            let rotation = selected * TAU / 8.;
                            paint_sector(bounds, range, rotation, sunny, fill, window);
                        }
                    },
                )
                .size(ui(SWATCH_SIDE, cx)),
            )
    }
}
