use gpui_kit::assets::IconName;
use gpui_kit::component::button::ButtonVariants;
use gpui_kit::component::{ActiveTheme, Disableable, Icon, h_flex, v_flex};
use gpui_kit::prelude::*;
use gpui_kit::{
    AnyElement, Context, Div, ExternalPaths, FontWeight, Role, SharedString, Stateful, Window, div,
    px,
};
use hopline_core::{Device, NearbyDevice};

use super::Shell;
use super::button::spring_button;
use super::parts::{self, stable_key};
use super::shape::DeviceShape;
use crate::motion;

pub const SIDEBAR_WIDTH: f32 = 256.;

const GAP: f32 = 2.;
const OVERVIEW_HEIGHT: f32 = 40.;
const HEADING_HEIGHT: f32 = 46.;
const DEVICE_HEIGHT: f32 = 52.;
const FIRST_DEVICE_TOP: f32 = OVERVIEW_HEIGHT + HEADING_HEIGHT + GAP * 2.;

impl Shell {
    pub(super) fn sidebar(&self, window: &mut Window, cx: &mut Context<Self>) -> Div {
        let snapshot = self.session.read(cx).snapshot.clone();
        let running = snapshot
            .transfers
            .iter()
            .filter(|transfer| !transfer.state.is_finished())
            .count();
        let indicator = self.selection_indicator(&snapshot.devices, window, cx);
        let devices: Vec<_> = snapshot
            .devices
            .iter()
            .map(|device| self.device_row(device, cx))
            .collect();
        let nearby: Vec<_> = snapshot
            .nearby
            .iter()
            .map(|device| nearby_row(device, cx))
            .collect();

        v_flex()
            .flex_shrink_0()
            .w(px(SIDEBAR_WIDTH))
            .h_full()
            .pl_3()
            .pr(px(10.))
            .pt_1()
            .pb_3()
            .child(
                v_flex()
                    .id("devices")
                    .flex_1()
                    .min_h_0()
                    .overflow_y_scroll()
                    .child(
                        v_flex()
                            .relative()
                            .gap(px(GAP))
                            .child(indicator)
                            .child(self.overview_row(running, cx))
                            .child(devices_heading(cx))
                            .children(devices),
                    )
                    .when(snapshot.devices.is_empty(), |list| {
                        list.child(
                            parts::supporting(
                                "Сопрягите устройство рядом или добавьте по коду",
                                cx,
                            )
                            .px_3()
                            .text_size(px(13.)),
                        )
                    })
                    .when(!nearby.is_empty(), |list| {
                        list.child(parts::label("Рядом в сети", cx).px_3().pt_4().pb_1())
                            .children(nearby)
                    }),
            )
            .child(
                parts::supporting(format!("Это устройство: {}", snapshot.me.name), cx)
                    .px_3()
                    .pt_2()
                    .truncate()
                    .text_size(px(13.)),
            )
    }

    fn selection_indicator(
        &self,
        devices: &[Device],
        window: &mut Window,
        cx: &mut Context<Self>,
    ) -> Div {
        let highlighted = self.drop_target.as_ref().or(self.selected.as_ref());
        let position = highlighted
            .and_then(|selected| devices.iter().position(|device| device.id == *selected));
        let (top, height) = match position {
            Some(index) => (
                FIRST_DEVICE_TOP + index as f32 * (DEVICE_HEIGHT + GAP),
                DEVICE_HEIGHT,
            ),
            None => (0., OVERVIEW_HEIGHT),
        };
        let spring = motion::in_pixels(motion::SPATIAL);
        let top = motion::follow("indicator-top", top, spring, window, cx);
        let height = motion::follow("indicator-height", height, spring, window, cx);
        div()
            .absolute()
            .left_0()
            .right_0()
            .top(px(top))
            .h(px(height))
            .rounded(px(16.))
            .bg(cx.theme().accent)
    }

    fn overview_row(&self, running: usize, cx: &mut Context<Self>) -> Stateful<Div> {
        let is_selected = self.selected.is_none();
        row("overview".into(), "Все передачи".into(), is_selected, cx)
            .h(px(OVERVIEW_HEIGHT))
            .px_3()
            .gap_3()
            .on_click(cx.listener(|this, _, _, cx| this.select(None, cx)))
            .child(Icon::new(IconName::ArrowUpDown).size(px(18.)))
            .child(
                div()
                    .flex_1()
                    .font_weight(FontWeight::SEMIBOLD)
                    .child("Все передачи"),
            )
            .when(running > 0, |row| {
                row.child(
                    div()
                        .text_size(px(12.))
                        .font_weight(FontWeight::BOLD)
                        .child(running.to_string()),
                )
            })
    }

    fn device_row(&self, device: &Device, cx: &mut Context<Self>) -> Stateful<Div> {
        let key = stable_key(&device.id);
        let is_selected = self.selected.as_ref() == Some(&device.id);
        let is_drop_target = self.drop_target.as_ref() == Some(&device.id);
        let (picked, dropped_on) = (device.id.clone(), device.id.clone());
        let status = if is_drop_target {
            "Отпустите, чтобы отправить"
        } else {
            connection(device)
        };
        let id = ("device", key).into();
        let row = row(id, device.name.clone().into(), is_selected, cx)
            .h(px(DEVICE_HEIGHT))
            .pl_2()
            .pr_3()
            .gap(px(10.))
            .on_click(cx.listener(move |this, _, _, cx| this.select(Some(picked.clone()), cx)))
            .on_drop(cx.listener(move |this, files: &ExternalPaths, _, cx| {
                cx.stop_propagation();
                this.drop_files(Some(dropped_on.clone()), files, cx);
            }));
        self.track_drop_target(row, device.id.clone(), cx)
            .child(DeviceShape::new(key, device, is_selected || is_drop_target))
            .child(
                v_flex()
                    .flex_1()
                    .min_w_0()
                    .child(
                        div()
                            .truncate()
                            .font_weight(FontWeight::SEMIBOLD)
                            .child(device.name.clone()),
                    )
                    .child(div().truncate().text_size(px(12.5)).child(status)),
            )
    }
}

pub(super) fn connection(device: &Device) -> &'static str {
    match (device.online, device.nearby) {
        (true, true) => "В сети, рядом",
        (true, false) => "В сети",
        (false, _) => "Не в сети",
    }
}

fn row(
    id: gpui_kit::ElementId,
    name: SharedString,
    is_selected: bool,
    cx: &Context<Shell>,
) -> Stateful<Div> {
    let (hover, ring) = (cx.theme().list_hover, cx.theme().ring);
    h_flex()
        .id(id)
        .relative()
        .flex_shrink_0()
        .w_full()
        .rounded(px(16.))
        .border_2()
        .border_color(gpui_kit::transparent_black())
        .cursor_pointer()
        .role(Role::Button)
        .aria_label(name)
        .aria_selected(is_selected)
        .tab_index(0)
        .focus_visible(move |style| style.border_color(ring))
        .when(is_selected, |row| {
            row.text_color(cx.theme().accent_foreground)
        })
        .when(!is_selected, |row| row.hover(move |style| style.bg(hover)))
}

fn devices_heading(cx: &mut Context<Shell>) -> Div {
    h_flex()
        .h(px(HEADING_HEIGHT))
        .flex_shrink_0()
        .pt(px(10.))
        .pl_3()
        .pr_1()
        .justify_between()
        .child(parts::label("Мои устройства", cx))
        .child(spring_button("add-device", 32., |button| {
            button
                .ghost()
                .w(px(32.))
                .icon(IconName::Plus)
                .tooltip("Добавить устройство")
                .accessibility_label("Добавить устройство")
                .on_click(cx.listener(|this, _, window, cx| this.open_pairing(window, cx)))
        }))
}

fn nearby_row(device: &NearbyDevice, cx: &mut Context<Shell>) -> AnyElement {
    let target = device.clone();
    let label = if device.requested {
        "Ждём"
    } else {
        "Сопрячь"
    };
    h_flex()
        .h(px(48.))
        .flex_shrink_0()
        .pl_3()
        .pr_1()
        .gap(px(10.))
        .child(Icon::new(parts::device_icon(device.kind)).size(px(20.)))
        .child(
            div()
                .flex_1()
                .min_w_0()
                .truncate()
                .font_weight(FontWeight::SEMIBOLD)
                .child(device.name.clone()),
        )
        .child(spring_button(
            ("pair", stable_key(&device.id)),
            32.,
            |button| {
                button
                    .secondary()
                    .label(label)
                    .disabled(device.requested)
                    .on_click(cx.listener(move |this, _, window, cx| {
                        this.request_pairing(&target, window, cx);
                    }))
            },
        ))
        .into_any_element()
}
