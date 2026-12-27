use std::path::Path;

use gpui_kit::assets::IconName;
use gpui_kit::component::{ActiveTheme, Icon, h_flex, v_flex};
use gpui_kit::prelude::*;
use gpui_kit::{Context, Div, FontWeight, Role, Stateful, Window, div};
use hopline_core::Transfer;

use super::Shell;
use super::parts::{self, stable_key};
use crate::scale::{around_text, text as text_size, ui};
use crate::{format, motion};

const TEXT_MAX_HEIGHT: f32 = 240.;
const SHOWN_FILES: usize = 6;
const ROW_HEIGHT: f32 = 48.;
const OUTER_CORNER: f32 = 22.;
const INNER_CORNER: f32 = 6.;
const ENTER_TRAVEL: f32 = 20.;
const STAGGER_TRAVEL: f32 = 12.;

pub fn list(transfer: &Transfer, window: &mut Window, cx: &mut Context<Shell>) -> Div {
    rows(stable_key(&transfer.id), &files_of(transfer), window, cx)
}

pub fn names(key: u64, names: &[String], window: &mut Window, cx: &mut Context<Shell>) -> Div {
    let files: Vec<_> = names.iter().map(|name| (name.clone(), None)).collect();
    rows(key, &files, window, cx)
}

fn rows(
    key: u64,
    files: &[(String, Option<String>)],
    window: &mut Window,
    cx: &mut Context<Shell>,
) -> Div {
    let shown = files.len().min(SHOWN_FILES);
    let entered = motion::presence(("files-enter", key), true, motion::SPATIAL, window, cx);
    let rows: Vec<_> = files[..shown]
        .iter()
        .enumerate()
        .map(|(index, (name, path))| {
            let travel = ENTER_TRAVEL + STAGGER_TRAVEL * index as f32;
            file_row(index, shown, name, path.as_deref(), cx).top(ui(travel * (1. - entered), cx))
        })
        .collect();
    let hidden = files.len() - shown;
    v_flex()
        .gap(ui(3., cx))
        .opacity(entered.clamp(0., 1.))
        .children(rows)
        .when(hidden > 0, |list| {
            list.child(
                div()
                    .px_4()
                    .pt_2()
                    .text_size(text_size(13.))
                    .child(format!("И ещё {}", format::files(hidden))),
            )
        })
}

pub fn text(transfer: &Transfer, cx: &Context<Shell>) -> Div {
    let theme = cx.theme();
    v_flex().children(transfer.text.clone().map(|content| {
        div()
            .id("page-text-content")
            .max_h(around_text(TEXT_MAX_HEIGHT, cx))
            .overflow_y_scroll()
            .p_4()
            .rounded(ui(OUTER_CORNER, cx))
            .bg(theme.muted)
            .text_color(theme.foreground)
            .text_size(text_size(15.))
            .child(content)
    }))
}

fn files_of(transfer: &Transfer) -> Vec<(String, Option<String>)> {
    if transfer.saved_paths.is_empty() {
        let names = transfer.file_names.iter();
        return names.map(|name| (name.clone(), None)).collect();
    }
    let name_of = |path: &String| {
        let name = Path::new(path).file_name();
        name.map_or_else(|| path.clone(), |name| name.to_string_lossy().into_owned())
    };
    let paths = transfer.saved_paths.iter();
    paths
        .map(|path| (name_of(path), Some(path.clone())))
        .collect()
}

fn file_row(
    index: usize,
    count: usize,
    name: &str,
    path: Option<&str>,
    cx: &Context<Shell>,
) -> Stateful<Div> {
    let theme = cx.theme();
    let (hover, ring) = (theme.list_hover, theme.ring);
    let corner = |is_outer| ui(if is_outer { OUTER_CORNER } else { INNER_CORNER }, cx);
    let (top, bottom) = (corner(index == 0), corner(index + 1 == count));
    h_flex()
        .id(("page-file", index))
        .relative()
        .h(around_text(ROW_HEIGHT, cx))
        .px_4()
        .gap(ui(12., cx))
        .rounded_t(top)
        .rounded_b(bottom)
        .border_2()
        .border_color(theme.muted)
        .bg(theme.muted)
        .text_color(theme.foreground)
        .child(Icon::new(IconName::File).size(ui(18., cx)))
        .child(
            div()
                .flex_1()
                .min_w_0()
                .truncate()
                .font_weight(FontWeight::SEMIBOLD)
                .child(name.to_owned()),
        )
        .when_some(path.map(str::to_owned), |row, path| {
            row.role(Role::Button)
                .aria_label(format!("Открыть {name}"))
                .tab_index(0)
                .cursor_pointer()
                .hover(move |style| style.bg(hover).border_color(hover))
                .focus_visible(move |style| style.border_color(ring))
                .on_click(move |_, _, cx| cx.open_with_system(Path::new(&path)))
                .child(
                    parts::label("Открыть", cx)
                        .flex_shrink_0()
                        .text_color(theme.info),
                )
        })
}
