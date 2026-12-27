use std::cell::Cell;
use std::rc::Rc;

use gpui_kit::assets::IconName;
use gpui_kit::component::button::ButtonVariants;
use gpui_kit::component::{ActiveTheme, h_flex, v_flex};
use gpui_kit::prelude::*;
use gpui_kit::{Bounds, Context, Div, Pixels, canvas, div};
use hopline_core::Device;

use super::actions::Pick;
use super::button::{SpringButton, spring_button};
use super::density::Density;
use super::menu::MenuItem;
use super::sidebar::connection;
use super::{Shell, parts};
use crate::scale::{around_text, text, ui};

const ACTION_HEIGHT: f32 = 40.;
const TITLE_WIDTH: f32 = 160.;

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
            .min_h(around_text(72., cx))
            .pl_5()
            .pr_4()
            .py_3()
            .gap_3()
            .flex_wrap()
            .child(
                v_flex()
                    .flex_grow(1.)
                    .flex_shrink(1.)
                    .flex_basis(ui(TITLE_WIDTH, cx))
                    .min_w_0()
                    .child(parts::title(title, 22.).truncate())
                    .child(parts::supporting(detail, cx).truncate()),
            )
            .when_some(device, |header, device| {
                header
                    .child(send_button(&device, Pick::Folders, self.density, cx))
                    .child(send_button(&device, Pick::Files, self.density, cx))
                    .child(device_menu(
                        device,
                        self.menu_button.clone(),
                        self.menu.is_open(),
                        cx,
                    ))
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
            .h(around_text(44., cx))
            .pl_5()
            .pr_2()
            .gap_4()
            .border_t_1()
            .border_color(cx.theme().border)
            .text_size(text(13.))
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

fn send_button(
    device: &Device,
    pick: Pick,
    density: Density,
    cx: &mut Context<Shell>,
) -> SpringButton {
    let id = device.id.clone();
    let (key, label, icon) = match pick {
        Pick::Files => ("send-files", "Отправить файлы", IconName::ArrowUp),
        Pick::Folders => ("send-folders", "Папку", IconName::Folder),
    };
    let button = spring_button(key, ACTION_HEIGHT, |button| {
        let button = match pick {
            Pick::Files => button.primary(),
            Pick::Folders => button.secondary(),
        };
        let button = if density.labels_actions() {
            button.px_4().label(label)
        } else {
            button.tooltip(label).accessibility_label(label)
        };
        button
            .icon(icon)
            .on_click(cx.listener(move |this, _, _, cx| this.pick_and_send(id.clone(), pick, cx)))
    });
    if density.labels_actions() {
        button
    } else {
        button.square()
    }
}

fn device_menu(
    device: Device,
    button_bounds: Rc<Cell<Bounds<Pixels>>>,
    is_open: bool,
    cx: &mut Context<Shell>,
) -> impl IntoElement + use<> {
    let measured = button_bounds.clone();
    div()
        .relative()
        .child(
            canvas(move |bounds, _, _| measured.set(bounds), |_, _, _, _| {})
                .absolute()
                .size_full(),
        )
        .child(
            spring_button("device-menu", ACTION_HEIGHT, |button| {
                button
                    .ghost()
                    .icon(IconName::EllipsisVertical)
                    .tooltip("Действия с устройством")
                    .accessibility_label("Действия с устройством")
                    .aria_expanded(is_open)
                    .on_click(cx.listener(move |this, _, window, cx| {
                        this.open_menu(menu_items(&device), button_bounds.get(), window, cx);
                    }))
            })
            .square(),
        )
}

fn menu_items(device: &Device) -> Vec<MenuItem> {
    let (trusted_id, forgotten_id) = (device.id.clone(), device.id.clone());
    let is_trusted = device.trusted;
    vec![
        MenuItem {
            icon: IconName::ShieldCheck,
            label: "Принимать без вопросов".into(),
            is_checked: is_trusted,
            is_destructive: false,
            action: Rc::new(move |shell, _, cx| {
                shell.set_trusted(trusted_id.clone(), !is_trusted, cx);
            }),
        },
        MenuItem {
            icon: IconName::Trash,
            label: "Удалить устройство".into(),
            is_checked: false,
            is_destructive: true,
            action: Rc::new(move |shell, _, cx| shell.forget(forgotten_id.clone(), cx)),
        },
    ]
}
