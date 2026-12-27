use std::rc::Rc;
use std::sync::Arc;
use std::time::Duration;

use gpui_kit::assets::IconName;
use gpui_kit::component::ActiveTheme;
use gpui_kit::component::button::ButtonVariants;
use gpui_kit::prelude::*;
use gpui_kit::{App, ClipboardItem, Div, ElementId, Entity, SharedString, Window, canvas, div};

use super::button::spring_button;
use super::parts;
use super::qr::QrPattern;
use crate::scale::ui;
use crate::settings::Settings;
use crate::{format, motion};

pub const CORNER: f32 = 40.;
const PADDING: f32 = 24.;
const BUTTON_TINT: f32 = 0.1;
const COPIED_FOR: Duration = Duration::from_millis(1800);

#[derive(IntoElement)]
pub struct CodeCard {
    id: ElementId,
    code: Option<SharedString>,
    side: f32,
}

impl CodeCard {
    pub fn new(id: &'static str, code: Option<String>, side: f32) -> Self {
        Self {
            id: id.into(),
            code: code.map(SharedString::from),
            side,
        }
    }
}

impl RenderOnce for CodeCard {
    fn render(self, window: &mut Window, cx: &mut App) -> impl IntoElement {
        let scheme = Settings::preferences(cx).scheme();
        let paper = scheme.color("accent.background", false);
        let ink = scheme.color("accent.foreground", false);
        let card = div()
            .flex()
            .flex_col()
            .flex_shrink_0()
            .gap(ui(18., cx))
            .p(ui(PADDING, cx))
            .w(ui(self.side, cx))
            .rounded(ui(CORNER, cx))
            .bg(paper)
            .text_color(ink);
        let qr_side = ui(self.side - 2. * PADDING, cx);
        let Some(code) = self.code else {
            return card.child(waiting(cx).size(qr_side));
        };
        let copied = window.use_keyed_state(motion::child(&self.id, "copied"), cx, |_, _| false);
        let is_copied = *copied.read(cx);
        let shown = motion::presence(self.id.clone(), true, motion::SPATIAL, window, cx);
        let pattern_id = ElementId::NamedChild(Arc::new(self.id.clone()), code.clone());
        let pattern = window.use_keyed_state(pattern_id, cx, |_, _| Rc::new(QrPattern::new(&code)));
        let pattern = pattern.read(cx).clone();
        let label = if is_copied {
            "Код скопирован".into()
        } else {
            format::shortened(&code)
        };
        let icon = if is_copied {
            IconName::Check
        } else {
            IconName::Copy
        };
        let font = if is_copied {
            cx.theme().font_family.clone()
        } else {
            cx.theme().mono_font_family.clone()
        };
        card.child(
            canvas(
                |_, _, _| {},
                move |bounds, _, window, _| {
                    if let Some(pattern) = pattern.as_ref() {
                        pattern.paint(bounds, ink, paper, window);
                    }
                },
            )
            .size(qr_side)
            .opacity(shown.clamp(0., 1.)),
        )
        .child(
            spring_button(motion::child(&self.id, "copy"), 48., move |button| {
                button
                    .ghost()
                    .bg(ink.opacity(BUTTON_TINT))
                    .text_color(ink)
                    .font_family(font)
                    .icon(icon)
                    .label(label)
                    .tooltip("Скопировать код целиком")
                    .on_click(move |_, _, cx| copy(&code, &copied, cx))
            })
            .stretched(),
        )
    }
}

fn waiting(cx: &App) -> Div {
    div()
        .flex()
        .items_center()
        .justify_center()
        .child(parts::title("Готовим код", 18.).pb(ui(CORNER, cx)))
}

fn copy(code: &SharedString, copied: &Entity<bool>, cx: &mut App) {
    cx.write_to_clipboard(ClipboardItem::new_string(code.to_string()));
    set_copied(copied, true, cx);
    let copied = copied.downgrade();
    cx.spawn(async move |cx| {
        cx.background_executor().timer(COPIED_FOR).await;
        cx.update(|cx| {
            if let Some(copied) = copied.upgrade() {
                set_copied(&copied, false, cx);
            }
        });
    })
    .detach();
}

fn set_copied(copied: &Entity<bool>, is_copied: bool, cx: &mut App) {
    copied.update(cx, |copied, cx| {
        *copied = is_copied;
        cx.notify();
    });
}
