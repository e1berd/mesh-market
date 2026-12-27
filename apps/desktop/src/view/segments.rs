use std::rc::Rc;

use gpui_kit::assets::IconName;
use gpui_kit::prelude::*;
use gpui_kit::{App, Role, SharedString, Window};

use super::group::{GroupButton, Tone, connected, group};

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
        let (id, selected) = (self.id, self.selected);
        let values: Vec<_> = self.segments.iter().map(|segment| segment.value).collect();
        let buttons = self
            .segments
            .into_iter()
            .enumerate()
            .map(|(index, segment)| {
                let is_selected = segment.value == selected;
                GroupButton {
                    id: (id, index).into(),
                    label: segment.label,
                    icon: segment.icon,
                    shows_label: true,
                    tone: if is_selected {
                        Tone::Strong
                    } else {
                        Tone::Quiet
                    },
                    is_selected,
                }
            })
            .collect();
        let buttons = connected(buttons, window, cx).into_iter().zip(values);
        group(id, cx)
            .role(Role::RadioGroup)
            .aria_label(self.label)
            .children(buttons.map(|(button, value)| {
                let on_select = self.on_select.clone();
                button
                    .role(Role::RadioButton)
                    .aria_selected(value == selected)
                    .on_click(move |_, window, cx| on_select(value, window, cx))
            }))
    }
}
