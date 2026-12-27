use gpui_kit::assets::IconName;
use gpui_kit::component::tooltip::Tooltip;
use gpui_kit::prelude::*;
use gpui_kit::{Context, Div, Role, Stateful, Window};

use super::Shell;
use super::actions::Pick;
use super::group::{GroupButton, Tone, connected, group};

#[derive(Clone, Copy, PartialEq)]
enum Send {
    Files,
    Folder,
    Text,
}

const CHOICES: [(Send, &str, &str, IconName); 3] = [
    (Send::Files, "Файлы", "Отправить файлы", IconName::ArrowUp),
    (Send::Folder, "Папка", "Отправить папку", IconName::Folder),
    (
        Send::Text,
        "Текст",
        "Отправить текст",
        IconName::MessageSquareText,
    ),
];

impl Shell {
    pub(super) fn send_group(
        &self,
        device_id: &str,
        window: &mut Window,
        cx: &mut Context<Self>,
    ) -> Stateful<Div> {
        let buttons = CHOICES
            .into_iter()
            .enumerate()
            .map(|(index, (choice, label, _, icon))| GroupButton {
                id: ("send", index).into(),
                label: label.into(),
                icon: Some(icon),
                shows_label: self.density.labels_actions(),
                tone: if choice == Send::Files {
                    Tone::Strong
                } else {
                    Tone::Soft
                },
                is_selected: false,
            })
            .collect();
        let buttons = connected(buttons, window, cx).into_iter().zip(CHOICES);
        group("send-group", cx)
            .role(Role::Group)
            .aria_label("Отправить")
            .flex_shrink_0()
            .children(buttons.map(|(button, (choice, _, description, _))| {
                let id = device_id.to_owned();
                button
                    .role(Role::Button)
                    .aria_label(description)
                    .tooltip(move |window, cx| Tooltip::new(description).build(window, cx))
                    .on_click(cx.listener(move |this, _, window, cx| match choice {
                        Send::Files => this.pick_and_send(id.clone(), Pick::Files, cx),
                        Send::Folder => this.pick_and_send(id.clone(), Pick::Folders, cx),
                        Send::Text => this.compose_text(id.clone(), window, cx),
                    }))
            }))
    }
}
