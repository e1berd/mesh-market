use gpui_kit::assets::IconName;
use gpui_kit::component::button::ButtonVariants;
use gpui_kit::component::{ActiveTheme, Icon, h_flex, v_flex};
use gpui_kit::prelude::*;
use gpui_kit::{
    Context, Div, ExternalPaths, FontWeight, Role, SharedString, Stateful, Window, div, px,
    relative,
};
use hopline_core::Device;

use super::button::spring_button;
use super::nearby::nearby_row;
use super::parts::{self, stable_key};
use super::shape::DeviceShape;
use super::{Page, Shell};
use crate::motion;
use crate::scale::{around_text, text, ui};

pub const SIDEBAR_WIDTH: f32 = 256.;

const GAP: f32 = 2.;
pub const MAX_WINDOW_SHARE: f32 = 0.4;
pub(super) const OVERVIEW_HEIGHT: f32 = 40.;
const HEADING_HEIGHT: f32 = 46.;
const DEVICE_HEIGHT: f32 = 52.;

impl Shell {
    pub(super) fn sidebar(&self, window: &mut Window, cx: &mut Context<Self>) -> Div {
        let snapshot = self.session.read(cx).snapshot.clone();
        let running = snapshot
            .transfers
            .iter()
            .filter(|transfer| !transfer.state.is_finished())
            .count();
        let is_broadcasting = snapshot.broadcast.is_some();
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
            .w(ui(SIDEBAR_WIDTH, cx))
            .max_w(relative(MAX_WINDOW_SHARE))
            .h_full()
            .pl_3()
            .pr(ui(10., cx))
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
                            .gap(ui(GAP, cx))
                            .child(indicator)
                            .child(self.overview_row(running, cx))
                            .child(self.broadcast_nav(is_broadcasting, cx))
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
                            .text_size(text(13.)),
                        )
                    })
                    .when(!nearby.is_empty(), |list| {
                        list.child(parts::label("Рядом в сети", cx).px_3().pt_4().pb_1())
                            .children(nearby)
                    }),
            )
            .child(self.this_device(window, cx))
            .child(self.settings_row(cx))
    }

    fn selection_indicator(
        &self,
        devices: &[Device],
        window: &mut Window,
        cx: &mut Context<Self>,
    ) -> Div {
        let selected = self
            .selected
            .as_ref()
            .filter(|_| self.page != Page::Broadcast);
        let highlighted = self.drop_target.as_ref().or(selected);
        let position = highlighted
            .and_then(|selected| devices.iter().position(|device| device.id == *selected));
        let (top, height) = match position {
            Some(index) => {
                let before =
                    around_text(OVERVIEW_HEIGHT * 2. + HEADING_HEIGHT, cx) + ui(GAP * 3., cx);
                let stride = around_text(DEVICE_HEIGHT, cx) + ui(GAP, cx);
                (
                    before + stride * index as f32,
                    around_text(DEVICE_HEIGHT, cx),
                )
            }
            None if self.page == Page::Broadcast => (
                around_text(OVERVIEW_HEIGHT, cx) + ui(GAP, cx),
                around_text(OVERVIEW_HEIGHT, cx),
            ),
            None => (px(0.), around_text(OVERVIEW_HEIGHT, cx)),
        };
        let is_visible = self.page != Page::Settings || self.drop_target.is_some();
        let opacity = motion::follow(
            "indicator-opacity",
            f32::from(u8::from(is_visible)),
            motion::EFFECTS,
            window,
            cx,
        );
        let spring = motion::in_pixels(motion::SPATIAL);
        let top = motion::follow("indicator-top", top.into(), spring, window, cx);
        let height = motion::follow("indicator-height", height.into(), spring, window, cx);
        div()
            .absolute()
            .left_0()
            .right_0()
            .top(px(top))
            .h(px(height))
            .opacity(opacity.clamp(0., 1.))
            .rounded(ui(16., cx))
            .bg(cx.theme().accent)
    }

    fn overview_row(&self, running: usize, cx: &mut Context<Self>) -> Stateful<Div> {
        let is_selected = self.selected.is_none() && self.page == Page::Transfers;
        row("overview".into(), "Все передачи".into(), is_selected, cx)
            .h(around_text(OVERVIEW_HEIGHT, cx))
            .px_3()
            .gap_3()
            .on_click(cx.listener(|this, _, _, cx| this.select(None, cx)))
            .child(Icon::new(IconName::ArrowUpDown).size(ui(18., cx)))
            .child(
                div()
                    .flex_1()
                    .min_w_0()
                    .truncate()
                    .font_weight(FontWeight::SEMIBOLD)
                    .child("Все передачи"),
            )
            .when(running > 0, |row| row.child(badge(running)))
    }

    fn settings_row(&self, cx: &mut Context<Self>) -> Stateful<Div> {
        let is_selected = self.page == Page::Settings;
        row("open-settings".into(), "Настройки".into(), is_selected, cx)
            .h(around_text(OVERVIEW_HEIGHT, cx))
            .px_3()
            .gap_3()
            .when(is_selected, |row| row.bg(cx.theme().accent))
            .on_click(cx.listener(|this, _, _, cx| this.open_settings(cx)))
            .child(Icon::new(IconName::Settings).size(ui(18., cx)))
            .child(div().font_weight(FontWeight::SEMIBOLD).child("Настройки"))
    }

    fn device_row(&self, device: &Device, cx: &mut Context<Self>) -> Stateful<Div> {
        let key = stable_key(&device.id);
        let is_selected =
            self.selected.as_ref() == Some(&device.id) && self.page == Page::Transfers;
        let is_drop_target = self.drop_target.as_ref() == Some(&device.id);
        let (picked, dropped_on) = (device.id.clone(), device.id.clone());
        let status = if is_drop_target {
            "Отпустите, чтобы отправить"
        } else {
            connection(device)
        };
        let id = ("device", key).into();
        let row = row(id, device.name.clone().into(), is_selected, cx)
            .h(around_text(DEVICE_HEIGHT, cx))
            .pl_2()
            .pr_3()
            .gap(ui(10., cx))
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
                    .child(div().truncate().text_size(text(12.5)).child(status)),
            )
    }
}

pub(super) fn badge(count: usize) -> Div {
    div()
        .text_size(text(12.))
        .font_weight(FontWeight::BOLD)
        .child(count.to_string())
}

pub(super) fn connection(device: &Device) -> &'static str {
    match (device.online, device.nearby) {
        (true, true) => "В сети, рядом",
        (true, false) => "В сети",
        (false, _) => "Не в сети",
    }
}

pub(super) fn row(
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
        .rounded(ui(16., cx))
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
        .h(around_text(HEADING_HEIGHT, cx))
        .flex_shrink_0()
        .pt(ui(10., cx))
        .pl_3()
        .pr_1()
        .justify_between()
        .child(
            parts::label("Мои устройства", cx)
                .flex_1()
                .min_w_0()
                .truncate(),
        )
        .child(
            spring_button("add-device", 32., |button| {
                button
                    .ghost()
                    .icon(IconName::Plus)
                    .tooltip("Добавить устройство")
                    .accessibility_label("Добавить устройство")
                    .on_click(cx.listener(|this, _, window, cx| this.open_pairing(window, cx)))
            })
            .square(),
        )
}
