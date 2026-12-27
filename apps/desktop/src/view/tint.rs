use gpui_kit::component::ActiveTheme;
use gpui_kit::{App, Hsla};
use hopline_core::TransferDirection;

#[derive(Clone, Copy)]
pub struct Tint {
    pub strong: Hsla,
    pub on_strong: Hsla,
    pub container: Hsla,
    pub on_container: Hsla,
}

impl Tint {
    pub fn of(direction: TransferDirection, cx: &App) -> Self {
        let theme = cx.theme();
        match direction {
            TransferDirection::Outgoing => Self {
                strong: theme.primary,
                on_strong: theme.primary_foreground,
                container: theme.accent,
                on_container: theme.accent_foreground,
            },
            TransferDirection::Incoming => Self {
                strong: theme.info,
                on_strong: theme.info_foreground,
                container: theme.group_box,
                on_container: theme.group_box_foreground,
            },
        }
    }
}
