use gpui_kit::{App, Pixels};

use crate::scale::around_text;

const FULL_WIDTH: f32 = 800.;
const MEDIUM_WIDTH: f32 = 620.;

#[derive(Clone, Copy, PartialEq, Eq)]
pub enum Density {
    Full,
    Medium,
    Narrow,
}

impl Density {
    pub fn for_window(width: Pixels, cx: &App) -> Self {
        if width >= around_text(FULL_WIDTH, cx) {
            Self::Full
        } else if width >= around_text(MEDIUM_WIDTH, cx) {
            Self::Medium
        } else {
            Self::Narrow
        }
    }

    pub fn shows_size(self) -> bool {
        self == Self::Full
    }

    pub fn shows_device(self) -> bool {
        self != Self::Narrow
    }

    pub fn labels_actions(self) -> bool {
        self != Self::Narrow
    }

    pub fn status_width(self) -> f32 {
        match self {
            Self::Full | Self::Medium => 176.,
            Self::Narrow => 124.,
        }
    }
}
