mod actions;
mod banners;
mod broadcast;
mod broadcast_row;
mod broadcast_running;
mod button;
mod code_card;
mod compose;
mod density;
mod drop;
mod empty;
mod group;
mod header;
mod hero;
mod hero_paint;
#[cfg(test)]
mod list_tests;
mod menu;
mod nearby;
mod pairing;
mod palettes;
mod parts;
mod qr;
pub mod search;
mod segments;
mod send_group;
mod settings;
mod shape;
mod sidebar;
mod table;
mod tabs;
#[cfg(test)]
mod tests;
mod this_device;
mod tint;
mod toolbar;
mod transfer_actions;
mod transfer_files;
mod transfer_page;
mod wave;
mod waves;

use std::cell::Cell;
use std::rc::Rc;

use gpui_kit::component::input::InputState;
use gpui_kit::component::notification::Notification;
use gpui_kit::component::{ActiveTheme, WindowExt, dialog::DialogId, h_flex, v_flex};
use gpui_kit::prelude::*;
use gpui_kit::{
    Bounds, Context, Div, Entity, FocusHandle, Pixels, ScrollHandle, Subscription, Window,
};
use hopline_core::{Device, TransferDirection};

use self::banners::Banner;
use self::density::Density;
use self::menu::Menu;
use self::tabs::TabLayout;
use crate::scale::{text, ui};
use crate::session::{Notice, Session, Status};
use crate::theme;

const PANE_CORNER: f32 = 20.;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum Page {
    Transfers,
    Broadcast,
    Settings,
}

pub struct Shell {
    session: Entity<Session>,
    search: Entity<InputState>,
    selected: Option<String>,
    name_input: Entity<InputState>,
    is_renaming: bool,
    code_input: Entity<InputState>,
    page: Page,
    tab: TransferDirection,
    tab_layout: TabLayout,
    opened_transfer: Option<String>,
    page_focus: FocusHandle,
    density: Density,
    menu: Menu,
    menu_button: Rc<Cell<Bounds<Pixels>>>,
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
        let name_input = cx.new(|cx| InputState::new(window, cx));
        let code_input = cx.new(|cx| InputState::new(window, cx).placeholder("Вставьте код"));
        let subscriptions = vec![
            cx.subscribe_in(&code_input, window, |this, _, event, window, cx| {
                this.handle_code_event(event, window, cx);
            }),
            cx.subscribe(&name_input, |this, _, event, cx| {
                this.handle_name_event(event, cx);
            }),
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
            name_input,
            is_renaming: false,
            code_input,
            page: Page::Transfers,
            tab: TransferDirection::Outgoing,
            tab_layout: Default::default(),
            opened_transfer: None,
            page_focus: cx.focus_handle(),
            density: Density::Full,
            menu: Menu::new(cx),
            menu_button: Rc::default(),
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
        self.page = Page::Transfers;
        self.opened_transfer = None;
        self.rows_scroll.scroll_to_top_of_item(0);
        cx.notify();
    }

    fn open_settings(&mut self, cx: &mut Context<Self>) {
        self.page = Page::Settings;
        self.opened_transfer = None;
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
            .rounded(ui(PANE_CORNER, cx))
            .bg(cx.theme().background);
        if self.page == Page::Settings {
            return pane
                .child(self.settings_page(window, cx))
                .children(self.drop_overlay(window, cx));
        }
        if let Some(transfer) = self.shown_transfer(cx) {
            return pane
                .child(self.transfer_page(&transfer, window, cx))
                .children(self.drop_overlay(window, cx));
        }
        match &self.session.read(cx).status {
            Status::Starting => pane.child(parts::empty(
                "Запускаем Hopline",
                "Обычно это занимает пару секунд",
                cx,
            )),
            Status::Failed(error) => {
                pane.child(parts::empty("Hopline не запустился", error.clone(), cx))
            }
            Status::Running if self.page == Page::Broadcast => pane
                .children(self.banner_list(window, cx).map(|list| list.pt_3()))
                .child(self.broadcast_page(window, cx))
                .children(self.drop_overlay(window, cx)),
            Status::Running => pane
                .child(self.header(window, cx))
                .children(self.banner_list(window, cx))
                .child(self.tab_row(window, cx))
                .child(self.transfer_table(window, cx))
                .child(self.footer(cx))
                .children(self.drop_overlay(window, cx)),
        }
    }
}

impl Render for Shell {
    fn render(&mut self, window: &mut Window, cx: &mut Context<Self>) -> impl IntoElement {
        self.density = Density::for_window(window.viewport_size().width, cx);
        let sidebar = self.sidebar(window, cx);
        let pane = self.pane(window, cx);
        let menu = self.menu_layer(window, cx);
        self.track_file_drag(v_flex().size_full(), cx)
            .bg(cx.theme().sidebar)
            .text_color(cx.theme().foreground)
            .text_size(text(14.))
            .on_action(cx.listener(Self::find_files))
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
            .children(menu)
    }
}
