use gpui_kit::component::ActiveTheme;
use gpui_kit::prelude::*;
use gpui_kit::{App, Window, div};

use super::code_card::{CORNER, CodeCard};
use crate::motion;
use crate::scale::ui;

const REACH: f32 = 30.;
const STROKE_OPACITY: f32 = 0.55;
const WAVES: u8 = 3;
const SECONDS_PER_WAVE: f32 = 4.5;

#[derive(IntoElement)]
pub struct BroadcastWaves {
    card: CodeCard,
}

impl BroadcastWaves {
    pub fn around(card: CodeCard) -> Self {
        Self { card }
    }
}

impl RenderOnce for BroadcastWaves {
    fn render(self, window: &mut Window, cx: &mut App) -> impl IntoElement {
        let seconds = motion::seconds(&"broadcast-waves".into(), true, window, cx);
        let color = cx.theme().primary;
        let waves: Vec<_> = (0..WAVES)
            .map(|index| {
                let offset = f32::from(index) / f32::from(WAVES);
                let travelled = (seconds / SECONDS_PER_WAVE + offset).fract();
                div()
                    .absolute()
                    .inset(ui(REACH * (1. - travelled), cx))
                    .rounded(ui(CORNER + REACH * travelled, cx))
                    .border_2()
                    .border_color(color.opacity(STROKE_OPACITY * (1. - travelled)))
            })
            .collect();
        div()
            .relative()
            .flex_shrink_0()
            .p(ui(REACH, cx))
            .children(waves)
            .child(self.card)
    }
}
