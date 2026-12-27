mod actions;
mod banners;
mod button;
mod drop;
mod empty;
mod header;
mod pairing;
mod parts;
mod shape;
mod sidebar;
mod table;
#[cfg(test)]
mod tests;
mod toolbar;
mod wave;

use gpui_kit::component::input::InputState;
use gpui_kit::component::notification::Notification;
use gpui_kit::component::{ActiveTheme, WindowExt, dialog::DialogId, h_flex, v_flex};
use gpui_kit::prelude::*;
use gpui_kit::{Context, Div, Entity, ScrollHandle, Subscription, Window, px};
use hopline_core::Device;

use self::banners::Banner;
use crate::session::{Notice, Session, Status};
use crate::theme;

pub struct Shell {
    session: Entity<Session>,
    search: Entity<InputState>,
    selected: Option<String>,
    banners: Vec<Banner>,
    is_dragging: bool,
    drop_target: Option<String>,
    rows_scroll: ScrollHandle,
    awaited_pairing: Option<(String, DialogId)>,
    _subscriptions: Vec<Subscription>,
}

impl Shell {
    pub fn new(session: Entity<Session>, window: &mut Window, cx: &mut Context<Self>) -> Self {
        let search = cx.new(|cx| InputState::new(window, cx).placeholder("Поиск по файлам"));
        let subscriptions = vec![
            cx.observe(&search, |_, _, cx| cx.notify()),
            cx.observe_in(&session, window, |this, _, window, cx| {
                this.refresh_banners(cx);
                this.finish_pairing(window, cx);
                this.forget_missing_selection(cx);
                cx.notify();
            }),
            cx.observe_window_appearance(window, |_, window, cx| theme::apply(Some(window), cx)),
            cx.subscribe_in(&session, window, |_, _, notice: &Notice, window, cx| {
                let notification = match notice {
                    Notice::Success(message) => Notification::success(message.clone()),
                    Notice::Failure(message) => Notification::error(message.clone()),
                };
                window.push_notification(notification, cx);
            }),
        ];
        let mut shell = Self {
            session,
            search,
            selected: None,
            banners: Vec::new(),
            is_dragging: false,
            drop_target: None,
            rows_scroll: ScrollHandle::new(),
            awaited_pairing: None,
            _subscriptions: subscriptions,
        };
        shell.refresh_banners(cx);
        shell
    }

    fn selected_device(&self, cx: &Context<Self>) -> Option<Device> {
        let selected = self.selected.as_deref()?;
        let devices = &self.session.read(cx).snapshot.devices;
        devices.iter().find(|device| device.id == selected).cloned()
    }

    fn select(&mut self, device_id: Option<String>, cx: &mut Context<Self>) {
        self.selected = device_id;
        self.rows_scroll.scroll_to_top_of_item(0);
        cx.notify();
    }

    fn forget_missing_selection(&mut self, cx: &mut Context<Self>) {
        if self.selected.is_some() && self.selected_device(cx).is_none() {
            self.selected = None;
        }
    }

    fn pane(&mut self, window: &mut Window, cx: &mut Context<Self>) -> Div {
        let pane = v_flex()
            .relative()
            .flex_1()
            .min_w_0()
            .h_full()
            .overflow_hidden()
            .rounded(px(20.))
            .bg(cx.theme().background);
        match &self.session.read(cx).status {
            Status::Starting => pane.child(parts::empty(
                "Запускаем Hopline",
                "Обычно это занимает пару секунд",
                cx,
            )),
            Status::Failed(error) => {
                pane.child(parts::empty("Hopline не запустился", error.clone(), cx))
            }
            Status::Running => pane
                .child(self.header(cx))
                .children(self.banner_list(window, cx))
                .child(self.transfer_table(window, cx))
                .child(self.footer(cx))
                .children(self.drop_overlay(window, cx)),
        }
    }
}

impl Render for Shell {
    fn render(&mut self, window: &mut Window, cx: &mut Context<Self>) -> impl IntoElement {
        let sidebar = self.sidebar(window, cx);
        let pane = self.pane(window, cx);
        self.track_file_drag(v_flex().size_full(), cx)
            .bg(cx.theme().sidebar)
            .text_color(cx.theme().foreground)
            .text_size(px(14.))
            .child(self.toolbar(cx))
            .child(
                h_flex()
                    .flex_1()
                    .min_h_0()
                    .pr_2()
                    .pb_2()
                    .items_start()
                    .child(sidebar)
                    .child(pane),
            )
    }
}
