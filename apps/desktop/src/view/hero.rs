use std::f32::consts::TAU;

use gpui_kit::component::{ActiveTheme, Icon};
use gpui_kit::prelude::*;
use gpui_kit::{App, Bounds, ElementId, Pixels, Role, Window, canvas, div};
use hopline_core::{Transfer, TransferDirection, TransferState};

use super::hero_paint::{HeroColors, HeroPose};
use super::parts;
use super::tint::Tint;
use crate::scale::ui;
use crate::{format, motion};
use gpui_kit::assets::IconName;

const MAX_SIDE: f32 = 290.;
const WINDOW_SHARE: f32 = 0.28;
const WAITING_ARC: f32 = 0.22;
const SECONDS_PER_SPIN: f32 = 2.4;
const SECONDS_PER_WAVE: f32 = 1.6;

#[derive(IntoElement)]
pub struct TransferHero {
    id: ElementId,
    state: TransferState,
    direction: TransferDirection,
    progress: f32,
}

impl TransferHero {
    pub fn new(key: u64, transfer: &Transfer) -> Self {
        Self {
            id: ("transfer-hero", key).into(),
            state: transfer.state,
            direction: transfer.direction,
            progress: format::progress(transfer),
        }
    }
}

impl RenderOnce for TransferHero {
    fn render(self, window: &mut Window, cx: &mut App) -> impl IntoElement {
        let is_finished = self.state.is_finished();
        let is_failed = is_finished && self.state != TransferState::Completed;
        let is_waiting = !is_finished && self.state != TransferState::Transferring;
        let mut follow = |name, target: f32, spring| {
            motion::follow(motion::child(&self.id, name), target, spring, window, cx)
        };
        let on = |is_on: bool| f32::from(u8::from(is_on));
        let shown = if is_waiting {
            WAITING_ARC
        } else {
            self.progress
        };
        let progress = follow("progress", shown, motion::SPATIAL_SLOW).clamp(0., 1.);
        let waiting = follow("waiting", on(is_waiting), motion::SPATIAL).clamp(0., 1.);
        let grown = follow("grown", on(is_finished), motion::SPATIAL_FAST);
        let tint = follow("tint", on(is_finished), motion::EFFECTS).clamp(0., 1.);
        let failed = follow("failed", on(is_failed), motion::SPATIAL).clamp(0., 1.);
        let mark = follow("mark", on(is_finished), motion::SPATIAL).clamp(0., 1.);

        let seconds = motion::seconds(&self.id, !is_finished, window, cx);
        let pose = HeroPose {
            progress,
            spin: waiting * (seconds / SECONDS_PER_SPIN).fract() * TAU,
            wave: (seconds / SECONDS_PER_WAVE).fract() * TAU,
            grown,
            tint,
            failed,
            mark,
        };
        let theme = cx.theme();
        let tones = Tint::of(self.direction, cx);
        let accent = if is_failed {
            theme.danger
        } else {
            tones.strong
        };
        let colors = HeroColors {
            rest: tones.container,
            accent,
            on_accent: if is_failed {
                theme.danger_foreground
            } else {
                tones.on_strong
            },
            track: motion::mix(tones.container, tones.strong, 0.25),
        };
        div()
            .id(self.id)
            .role(Role::ProgressIndicator)
            .aria_label("Ход передачи")
            .aria_numeric_value(f64::from(self.progress * 100.).round())
            .aria_min_numeric_value(0.)
            .aria_max_numeric_value(100.)
            .relative()
            .flex()
            .flex_shrink_0()
            .items_center()
            .justify_center()
            .size(ui(MAX_SIDE, cx).min(window.viewport_size().width * WINDOW_SHARE))
            .text_color(tones.on_container)
            .child(
                canvas(
                    |_, _, _| {},
                    move |bounds: Bounds<Pixels>, _, window, _| pose.paint(bounds, colors, window),
                )
                .absolute()
                .inset_0()
                .size_full(),
            )
            .child(
                div()
                    .absolute()
                    .opacity((1. - tint) * (1. - waiting))
                    .flex()
                    .items_baseline()
                    .child(parts::title(percent(self.progress), 68.))
                    .child(parts::title("%", 34.)),
            )
            .child(
                div()
                    .absolute()
                    .opacity((1. - tint) * waiting)
                    .child(Icon::new(direction_icon(self.direction)).size(ui(72., cx))),
            )
    }
}

fn percent(progress: f32) -> String {
    format!("{:.0}", (progress * 100.).floor())
}

fn direction_icon(direction: TransferDirection) -> IconName {
    match direction {
        TransferDirection::Outgoing => IconName::ArrowUp,
        TransferDirection::Incoming => IconName::ArrowDown,
    }
}
