use gpui_kit::assets::IconName;
use gpui_kit::component::{ActiveTheme, Icon, v_flex};
use gpui_kit::prelude::*;
use gpui_kit::{Context, Div, DragMoveEvent, ExternalPaths, Stateful, Window, div};
use hopline_core::Device;

use super::{Page, Shell, parts};
use crate::motion;
use crate::scale::{text, ui};
use crate::session::Notice;

const TRAVEL: f32 = 28.;

impl Shell {
    pub(super) fn track_file_drag(&mut self, root: Div, cx: &mut Context<Self>) -> Div {
        if self.is_dragging && !cx.has_active_drag() {
            self.is_dragging = false;
            self.drop_target = None;
        }
        root.on_drag_move(
            cx.listener(|this, _: &DragMoveEvent<ExternalPaths>, _, cx| {
                if !this.is_dragging {
                    this.is_dragging = true;
                    cx.notify();
                }
            }),
        )
        .on_drop(cx.listener(|this, files: &ExternalPaths, _, cx| {
            this.drop_files(this.default_drop_target(cx), files, cx);
        }))
    }

    pub(super) fn track_drop_target(
        &self,
        row: Stateful<Div>,
        device_id: String,
        cx: &mut Context<Self>,
    ) -> Stateful<Div> {
        row.on_drag_move(
            cx.listener(move |this, event: &DragMoveEvent<ExternalPaths>, _, cx| {
                let is_over = event.bounds.contains(&event.event.position);
                let is_target = this.drop_target.as_ref() == Some(&device_id);
                if is_over != is_target {
                    this.drop_target = is_over.then(|| device_id.clone());
                    cx.notify();
                }
            }),
        )
    }

    pub(super) fn drop_files(
        &mut self,
        target: Option<String>,
        files: &ExternalPaths,
        cx: &mut Context<Self>,
    ) {
        self.is_dragging = false;
        self.drop_target = None;
        if target.is_none() && self.page == Page::Broadcast {
            self.broadcast(files.paths().to_vec(), cx);
            return;
        }
        match target {
            Some(device_id) => {
                self.send(device_id.clone(), files.paths().to_vec(), cx);
                self.select(Some(device_id), cx);
            }
            None => self.session.update(cx, |_, cx| {
                cx.emit(Notice::Failure("Бросьте файлы на устройство слева".into()));
            }),
        }
        cx.notify();
    }

    fn default_drop_target(&self, cx: &Context<Self>) -> Option<String> {
        if self.page == Page::Broadcast {
            return None;
        }
        let devices = &self.session.read(cx).snapshot.devices;
        match devices.as_slice() {
            [only] => Some(only.id.clone()),
            _ => self.selected.clone(),
        }
    }

    fn hovered_device(&self, cx: &Context<Self>) -> Option<Device> {
        let target = self.drop_target.clone().or(self.default_drop_target(cx))?;
        let devices = &self.session.read(cx).snapshot.devices;
        devices.iter().find(|device| device.id == target).cloned()
    }

    pub(super) fn drop_overlay(
        &self,
        window: &mut Window,
        cx: &mut Context<Self>,
    ) -> Option<impl IntoElement + use<>> {
        let opacity = motion::follow(
            "drop-opacity",
            f32::from(u8::from(self.is_dragging)),
            motion::EFFECTS,
            window,
            cx,
        );
        let rise = motion::follow(
            "drop-rise",
            f32::from(u8::from(self.is_dragging)),
            motion::SPATIAL_FAST,
            window,
            cx,
        );
        if opacity <= 0. {
            return None;
        }
        let (title, detail) = match self.hovered_device(cx) {
            Some(device) => (
                format!("Отправить на {}", device.name),
                "Для другого устройства наведите файлы на его строку слева",
            ),
            None if self.page == Page::Broadcast => (
                "Раздать всем".into(),
                "Файлы скачает любой, у кого есть код",
            ),
            None => (
                "Выберите устройство".into(),
                "Наведите файлы на его строку слева",
            ),
        };
        let theme = cx.theme();
        Some(
            v_flex()
                .absolute()
                .inset_0()
                .items_center()
                .justify_center()
                .rounded(ui(20., cx))
                .bg(theme.accent)
                .text_color(theme.accent_foreground)
                .opacity(opacity.clamp(0., 1.))
                .child(
                    v_flex()
                        .relative()
                        .top(ui(TRAVEL * (1. - rise), cx))
                        .items_center()
                        .gap_3()
                        .child(Icon::new(IconName::ArrowUp).size(ui(44., cx)))
                        .child(parts::title(title, 24.))
                        .child(div().text_size(text(15.)).child(detail)),
                ),
        )
    }
}
