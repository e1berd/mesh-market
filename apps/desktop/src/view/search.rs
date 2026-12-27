use gpui_kit::assets::IconName;
use gpui_kit::component::input::Input;
use gpui_kit::component::{ActiveTheme, Icon, h_flex};
use gpui_kit::prelude::*;
use gpui_kit::{App, Context, Div, Focusable, KeyBinding, Window, actions, div};
use hopline_core::Transfer;

use super::Shell;
use crate::format;
use crate::scale::{around_text, ui};

const FIELD_WIDTH: f32 = 360.;
const FIELD_HEIGHT: f32 = 36.;

actions!(search, [FindFiles]);

pub fn install(cx: &mut App) {
    let shortcut = if cfg!(target_os = "macos") {
        "cmd-f"
    } else {
        "ctrl-f"
    };
    cx.bind_keys([KeyBinding::new(shortcut, FindFiles, None)]);
}

impl Shell {
    pub(super) fn search_query(&self, cx: &Context<Self>) -> String {
        self.search.read(cx).value().trim().to_lowercase()
    }

    pub(super) fn find_files(
        &mut self,
        _: &FindFiles,
        window: &mut Window,
        cx: &mut Context<Self>,
    ) {
        self.is_settings_open = false;
        self.opened_transfer = None;
        window.focus(&self.search.focus_handle(cx), cx);
        cx.notify();
    }

    pub(super) fn search_bar(&self, cx: &mut Context<Self>) -> Option<Div> {
        let has_files = self.listed_transfers(cx).next().is_some();
        if !has_files && self.search_query(cx).is_empty() {
            return None;
        }
        let theme = cx.theme();
        let height = around_text(FIELD_HEIGHT, cx);
        let field = Input::new(&self.search)
            .aria_label("Поиск по списку файлов")
            .prefix(
                Icon::new(IconName::Search)
                    .size(ui(16., cx))
                    .text_color(theme.muted_foreground),
            )
            .cleanable(true)
            .bordered(false)
            .h(height)
            .rounded(height / 2.)
            .bg(theme.muted);
        Some(
            h_flex().flex_shrink_0().px_4().pb_2().child(
                div()
                    .flex_1()
                    .min_w_0()
                    .max_w(around_text(FIELD_WIDTH, cx))
                    .child(field),
            ),
        )
    }
}

pub fn matches(transfer: &Transfer, query: &str) -> bool {
    query.is_empty()
        || match &transfer.text {
            Some(text) => text.to_lowercase().contains(query),
            None => !transfer.is_text && matching_file(transfer, query).is_some(),
        }
}

pub fn title(transfer: &Transfer, query: &str) -> String {
    if transfer.is_text {
        let text = transfer.text.as_deref();
        return text.map_or_else(|| "Текст".into(), format::first_line);
    }
    let mut names = transfer.file_names.clone();
    if !query.is_empty()
        && let Some(index) = matching_file(transfer, query)
    {
        names[..=index].rotate_right(1);
    }
    format::title(&names)
}

fn matching_file(transfer: &Transfer, query: &str) -> Option<usize> {
    let mut names = transfer.file_names.iter();
    names.position(|name| name.to_lowercase().contains(query))
}
