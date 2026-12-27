use std::path::PathBuf;

use gpui_kit::assets::IconName;
use gpui_kit::component::button::{Button, ButtonVariants};
use gpui_kit::component::menu::{DropdownMenu, PopupMenuItem};
use gpui_kit::component::{ActiveTheme, h_flex, v_flex};
use gpui_kit::prelude::*;
use gpui_kit::{Context, ExternalPaths, PathPromptOptions, div};
use hopline_core::Device;

use super::{Shell, parts};

impl Shell {
    pub(super) fn devices_page(&self, cx: &mut Context<Self>) -> impl IntoElement + use<> {
        let snapshot = self.session.read(cx).snapshot.clone();
        let is_empty = snapshot.devices.is_empty();
        v_flex()
            .gap_6()
            .child(
                h_flex()
                    .justify_between()
                    .child(parts::page_title("Устройства"))
                    .child(self.pairing_toggle(cx)),
            )
            .child(
                parts::card(cx).child(
                    h_flex()
                        .gap_4()
                        .child(parts::badge(parts::device_icon(snapshot.me.kind), true, cx))
                        .child(parts::heading(snapshot.me.name, "Это устройство", cx)),
                ),
            )
            .when(self.is_pairing_open, |page| {
                page.child(self.pairing_card(cx))
            })
            .children(self.nearby(&snapshot.nearby, cx))
            .when(is_empty, |page| {
                page.child(parts::empty(
                    IconName::Smartphone,
                    "Пока нет сопряжённых устройств",
                    "Откройте Hopline на другом устройстве в той же сети или сопрягите его по коду",
                    cx,
                ))
            })
            .when(!is_empty, |page| {
                page.child(
                    parts::section("Сопряжённые", cx).children(
                        snapshot
                            .devices
                            .into_iter()
                            .map(|device| self.device_card(device, cx)),
                    ),
                )
            })
    }

    fn device_card(&self, device: Device, cx: &mut Context<Self>) -> impl IntoElement + use<> {
        let detail = match (device.online, device.trusted) {
            (true, true) => "В сети · принимаем без вопросов",
            (true, false) => "В сети",
            (false, true) => "Не в сети · принимаем без вопросов",
            (false, false) => "Не в сети",
        };
        let highlight = cx.theme().accent;
        let drop_target = device.id.clone();
        parts::card(cx)
            .id(("device", stable_key(&device.id)))
            .drag_over::<ExternalPaths>(move |style, _, _, _| style.bg(highlight))
            .on_drop(cx.listener(move |this, dropped: &ExternalPaths, _, cx| {
                this.send(drop_target.clone(), dropped.paths().to_vec(), cx);
            }))
            .child(
                h_flex()
                    .gap_4()
                    .child(parts::badge(parts::device_icon(device.kind), false, cx))
                    .child(parts::heading(device.name.clone(), detail, cx))
                    .child(self.send_button(&device, cx))
                    .child(self.device_menu(&device, cx)),
            )
            .child(
                div()
                    .text_xs()
                    .text_color(cx.theme().muted_foreground)
                    .child("Файлы и папки можно перетащить прямо сюда"),
            )
    }

    fn send_button(&self, device: &Device, cx: &mut Context<Self>) -> Button {
        let id = device.id.clone();
        Button::new(("send", stable_key(&id)))
            .primary()
            .icon(IconName::ArrowUp)
            .label("Отправить")
            .on_click(cx.listener(move |this, _, _, cx| this.pick_and_send(id.clone(), false, cx)))
    }

    fn device_menu(&self, device: &Device, cx: &mut Context<Self>) -> impl IntoElement + use<> {
        let shell = cx.entity();
        let Device { id, trusted, .. } = device.clone();
        Button::new(("menu", stable_key(&id)))
            .ghost()
            .icon(IconName::Ellipsis)
            .accessibility_label("Действия с устройством")
            .dropdown_menu(move |menu, _, _| {
                let item = |label: &'static str, action: DeviceAction| {
                    let (shell, id) = (shell.clone(), id.clone());
                    PopupMenuItem::new(label).on_click(move |_, _, cx| {
                        shell.update(cx, |shell, cx| shell.act(action, id.clone(), cx));
                    })
                };
                menu.item(item("Отправить папку", DeviceAction::SendFolder))
                    .item(if trusted {
                        item("Спрашивать перед приёмом", DeviceAction::Trust(false))
                    } else {
                        item("Принимать без вопросов", DeviceAction::Trust(true))
                    })
                    .item(item("Удалить устройство", DeviceAction::Forget))
            })
    }

    fn act(&mut self, action: DeviceAction, id: String, cx: &mut Context<Self>) {
        match action {
            DeviceAction::SendFolder => self.pick_and_send(id, true, cx),
            DeviceAction::Trust(trusted) => self.session.update(cx, |session, cx| {
                session.run(
                    move |node| async move { node.set_trusted(&id, trusted) },
                    |_, _, _| {},
                    cx,
                );
            }),
            DeviceAction::Forget => self.session.update(cx, |session, cx| {
                session.run(
                    move |node| async move { node.forget(&id).await },
                    |_, _, _| {},
                    cx,
                );
            }),
        }
    }

    fn pick_and_send(&mut self, device_id: String, directories: bool, cx: &mut Context<Self>) {
        let selection = cx.prompt_for_paths(PathPromptOptions {
            files: !directories,
            directories,
            multiple: true,
            prompt: Some("Отправить".into()),
        });
        cx.spawn(async move |this, cx| {
            if let Ok(Ok(Some(paths))) = selection.await {
                let _ = this.update(cx, |this, cx| this.send(device_id, paths, cx));
            }
        })
        .detach();
    }

    fn send(&mut self, device_id: String, paths: Vec<PathBuf>, cx: &mut Context<Self>) {
        self.session
            .update(cx, |session, cx| session.send(device_id, paths, cx));
    }
}

#[derive(Clone, Copy)]
enum DeviceAction {
    SendFolder,
    Trust(bool),
    Forget,
}

pub(super) fn stable_key(id: &str) -> u64 {
    use std::hash::{DefaultHasher, Hash, Hasher};
    let mut hasher = DefaultHasher::new();
    id.hash(&mut hasher);
    hasher.finish()
}
