use std::rc::Rc;

use gpui_kit::assets::IconName;
use gpui_kit::component::{ActiveTheme, Icon, h_flex};
use gpui_kit::prelude::*;
use gpui_kit::{App, ElementId, FontWeight, Role, SharedString, Window};

use crate::motion;
use crate::scale::{around_text, ui};

const HEIGHT: f32 = 40.;
const RESTING_CORNER: f32 = 8.;

type Handler<T> = Rc<dyn Fn(T, &mut Window, &mut App)>;

pub struct Segment<T> {
    pub value: T,
    pub label: SharedString,
    pub icon: Option<IconName>,
}

#[derive(IntoElement)]
pub struct Segments<T: Copy + PartialEq + 'static> {
    id: &'static str,
    label: &'static str,
    selected: T,
    segments: Vec<Segment<T>>,
    on_select: Handler<T>,
}

impl<T: Copy + PartialEq + 'static> Segments<T> {
    pub fn new(
        id: &'static str,
        label: &'static str,
        selected: T,
        segments: Vec<Segment<T>>,
        on_select: impl Fn(T, &mut Window, &mut App) + 'static,
    ) -> Self {
        Self {
            id,
            label,
            selected,
            segments,
            on_select: Rc::new(on_select),
        }
    }
}

impl<T: Copy + PartialEq + 'static> RenderOnce for Segments<T> {
    fn render(self, window: &mut Window, cx: &mut App) -> impl IntoElement {
        let (id, selected, on_select) = (self.id, self.selected, self.on_select);
        let segments: Vec<_> = self
            .segments
            .into_iter()
            .enumerate()
            .map(|(index, segment)| {
                let is_selected = segment.value == selected;
                let id = ElementId::from((id, index));
                segment.render(id, is_selected, on_select.clone(), window, cx)
            })
            .collect();
        h_flex()
            .id(id)
            .role(Role::RadioGroup)
            .aria_label(self.label)
            .flex_wrap()
            .gap(ui(3., cx))
            .children(segments)
    }
}

impl<T: Copy + 'static> Segment<T> {
    fn render(
        self,
        id: ElementId,
        is_selected: bool,
        on_select: Handler<T>,
        window: &mut Window,
        cx: &mut App,
    ) -> impl IntoElement + use<T> {
        let height = around_text(HEIGHT, cx);
        let target = f32::from(u8::from(is_selected));
        let mut follow =
            |name, spring| motion::follow(motion::child(&id, name), target, spring, window, cx);
        let shape = follow("shape", motion::SPATIAL_FAST);
        let tint = follow("tint", motion::EFFECTS);
        let (resting, full) = (ui(RESTING_CORNER, cx), height / 2.);
        let theme = cx.theme();
        let (hover, ring, value) = (theme.list_hover, theme.ring, self.value);
        let background = motion::mix(theme.muted, theme.primary, tint);
        let foreground = motion::mix(theme.foreground, theme.primary_foreground, tint);
        h_flex()
            .id(id)
            .role(Role::RadioButton)
            .aria_label(self.label.clone())
            .aria_selected(is_selected)
            .tab_index(0)
            .cursor_pointer()
            .h(height)
            .px(ui(14., cx) + ui(4., cx) * shape)
            .gap(ui(8., cx))
            .rounded((resting + (full - resting) * shape).clamp(resting, full))
            .border_2()
            .border_color(background)
            .bg(background)
            .text_color(foreground)
            .font_weight(FontWeight::SEMIBOLD)
            .focus_visible(move |style| style.border_color(ring))
            .when(!is_selected, |segment| {
                segment.hover(move |style| style.bg(hover).border_color(hover))
            })
            .on_click(move |_, window, cx| on_select(value, window, cx))
            .children(
                self.icon
                    .map(|icon| Icon::new(icon).size(ui(18., cx)).text_color(foreground)),
            )
            .child(self.label)
    }
}
