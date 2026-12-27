use gpui_kit::assets::IconName;
use gpui_kit::component::button::{Button, ButtonVariants};
use gpui_kit::component::menu::{DropdownMenu, PopupMenuItem};
use gpui_kit::component::{ActiveTheme, h_flex, v_flex};
use gpui_kit::prelude::*;
use gpui_kit::{Anchor, Context, Div, div, px};
use hopline_core::Device;

use super::actions::Pick;
use super::button::spring_button;
use super::sidebar::connection;
use super::{Shell, parts};

const ACTION_HEIGHT: f32 = 40.;

impl Shell {
    pub(super) fn header(&self, cx: &mut Context<Self>) -> Div {
        let device = self.selected_device(cx);
        let (title, detail) = match &device {
            Some(device) => (
                device.name.clone(),
                match (device.online, device.trusted) {
                    (false, _) => "Не в сети, файлы уйдут при появлении".into(),
                    (true, true) => format!("{}, принимаем без вопросов", connection(device)),
                    (true, false) => connection(device).into(),
                },
            ),
            None => ("Все передачи".into(), self.overview_detail(cx)),
        };
        h_flex()
            .flex_shrink_0()
            .min_h(px(72.))
            .pl_5()
            .pr_4()
            .py_3()
            .gap_3()
            .child(
                v_flex()
                    .flex_1()
                    .min_w_0()
                    .child(parts::title(title, 22.).truncate())
                    .child(parts::supporting(detail, cx).truncate()),
            )
            .when_some(device, |header, device| {
                header
                    .child(send_button(&device, Pick::Folders, cx))
                    .child(send_button(&device, Pick::Files, cx))
                    .child(device_menu(device, cx))
            })
    }

    fn overview_detail(&self, cx: &Context<Self>) -> String {
        let transfers = &self.session.read(cx).snapshot.transfers;
        match transfers
            .iter()
            .filter(|transfer| !transfer.state.is_finished())
            .count()
        {
            0 => "Нет активных передач".into(),
            running => format!("Активных передач: {running}"),
        }
    }

    pub(super) fn footer(&self, cx: &mut Context<Self>) -> Div {
        let session = self.session.read(cx);
        let folder = session.receive_dir.clone();
        let hint = if session.snapshot.devices.is_empty() {
            ""
        } else {
            "Файлы и папки можно перетащить в окно"
        };
        h_flex()
            .flex_shrink_0()
            .h(px(44.))
            .pl_5()
            .pr_2()
            .gap_4()
            .border_t_1()
            .border_color(cx.theme().border)
            .text_size(px(13.))
            .child(parts::supporting(hint, cx).flex_1().min_w_0().truncate())
            .child(spring_button("receive-folder", 32., |button| {
                button
                    .ghost()
                    .icon(IconName::Folder)
                    .label("Полученные файлы")
                    .on_click(move |_, _, cx| cx.open_with_system(&folder))
            }))
    }
}

fn send_button(device: &Device, pick: Pick, cx: &mut Context<Shell>) -> impl IntoElement + use<> {
    let id = device.id.clone();
    let (key, label, icon) = match pick {
        Pick::Files => ("send-files", "Отправить файлы", IconName::ArrowUp),
        Pick::Folders => ("send-folders", "Папку", IconName::Folder),
    };
    spring_button(key, ACTION_HEIGHT, |button| {
        match pick {
            Pick::Files => button.primary(),
            Pick::Folders => button.secondary(),
        }
        .px_4()
        .icon(icon)
        .label(label)
        .on_click(cx.listener(move |this, _, _, cx| this.pick_and_send(id.clone(), pick, cx)))
    })
}

fn device_menu(device: Device, cx: &mut Context<Shell>) -> impl IntoElement + use<> {
    let shell = cx.entity();
    div().child(
        Button::new("device-menu")
            .ghost()
            .size(px(ACTION_HEIGHT))
            .rounded(px(ACTION_HEIGHT / 2.))
            .icon(IconName::EllipsisVertical)
            .tooltip("Действия с устройством")
            .accessibility_label("Действия с устройством")
            .dropdown_menu_with_anchor(Anchor::TopRight, move |menu, _, _| {
                let (trusting, forgetting) = (shell.clone(), shell.clone());
                let (trusted_id, forgotten_id) = (device.id.clone(), device.id.clone());
                let is_trusted = device.trusted;
                menu.item(
                    PopupMenuItem::new("Принимать без вопросов")
                        .checked(is_trusted)
                        .on_click(move |_, _, cx| {
                            trusting.update(cx, |shell, cx| {
                                shell.set_trusted(trusted_id.clone(), !is_trusted, cx);
                            });
                        }),
                )
                .item(
                    PopupMenuItem::new("Удалить устройство").on_click(move |_, _, cx| {
                        forgetting.update(cx, |shell, cx| shell.forget(forgotten_id.clone(), cx));
                    }),
                )
            }),
    )
}
