mod devices;
mod incoming;
mod pairing;
mod parts;
mod transfers;

use gpui_kit::assets::IconName;
use gpui_kit::component::input::InputState;
use gpui_kit::component::notification::Notification;
use gpui_kit::component::sidebar::{Sidebar, SidebarGroup, SidebarMenu, SidebarMenuItem};
use gpui_kit::component::{ActiveTheme, TitleBar, WindowExt, h_flex, v_flex};
use gpui_kit::prelude::*;
use gpui_kit::{Context, Entity, Subscription, Window, div, px};

use crate::session::{Notice, Session, Status};

#[derive(Clone, Copy, PartialEq, Eq)]
enum Page {
    Devices,
    Transfers,
}

pub struct Shell {
    session: Entity<Session>,
    page: Page,
    code_input: Entity<InputState>,
    is_pairing_open: bool,
    _subscriptions: Vec<Subscription>,
}

impl Shell {
    pub fn new(session: Entity<Session>, window: &mut Window, cx: &mut Context<Self>) -> Self {
        let code_input =
            cx.new(|cx| InputState::new(window, cx).placeholder("Код с другого устройства"));
        let subscriptions = vec![
            cx.observe(&session, |_, _, cx| cx.notify()),
            cx.subscribe_in(&session, window, |_, _, notice: &Notice, window, cx| {
                let notification = match notice {
                    Notice::Success(message) => Notification::success(message.clone()),
                    Notice::Failure(message) => Notification::error(message.clone()),
                };
                window.push_notification(notification, cx);
            }),
        ];
        Self {
            session,
            page: Page::Devices,
            code_input,
            is_pairing_open: false,
            _subscriptions: subscriptions,
        }
    }

    fn menu_item(
        &self,
        label: &'static str,
        icon: IconName,
        page: Page,
        cx: &mut Context<Self>,
    ) -> SidebarMenuItem {
        SidebarMenuItem::new(label)
            .icon(icon)
            .active(self.page == page)
            .on_click(cx.listener(move |this, _, _, cx| {
                this.page = page;
                cx.notify();
            }))
    }

    fn sidebar(&self, cx: &mut Context<Self>) -> impl IntoElement + use<> {
        let menu = SidebarMenu::new()
            .child(self.menu_item("Устройства", IconName::Monitor, Page::Devices, cx))
            .child(self.menu_item("Передачи", IconName::ArrowUpDown, Page::Transfers, cx));
        Sidebar::new("navigation")
            .w(px(220.))
            .child(SidebarGroup::new("Hopline").child(menu))
    }

    fn content(&self, cx: &mut Context<Self>) -> impl IntoElement + use<> {
        let page = match (&self.session.read(cx).status, self.page) {
            (Status::Starting, _) => parts::empty(
                IconName::LoaderCircle,
                "Запускаем узел",
                "Обычно это занимает пару секунд",
                cx,
            )
            .into_any_element(),
            (Status::Failed(error), _) => parts::empty(
                IconName::TriangleAlert,
                "Узел не запустился",
                error.clone(),
                cx,
            )
            .into_any_element(),
            (Status::Running, Page::Devices) => self.devices_page(cx).into_any_element(),
            (Status::Running, Page::Transfers) => self.transfers_page(cx).into_any_element(),
        };
        div()
            .id("content")
            .flex_1()
            .min_w_0()
            .h_full()
            .overflow_y_scroll()
            .child(
                v_flex()
                    .w_full()
                    .max_w(px(760.))
                    .mx_auto()
                    .p_6()
                    .gap_6()
                    .children(self.incoming(cx))
                    .child(page),
            )
    }
}

impl Render for Shell {
    fn render(&mut self, _: &mut Window, cx: &mut Context<Self>) -> impl IntoElement {
        v_flex()
            .size_full()
            .bg(cx.theme().background)
            .text_color(cx.theme().foreground)
            .child(TitleBar::new())
            .child(
                h_flex()
                    .flex_1()
                    .min_h_0()
                    .items_start()
                    .child(self.sidebar(cx))
                    .child(self.content(cx)),
            )
    }
}
