use std::time::Duration;

use gpui_kit::assets::IconName;
use gpui_kit::base::MotionReveal;
use gpui_kit::component::button::ButtonVariants;
use gpui_kit::component::{ActiveTheme, Icon, h_flex, v_flex};
use gpui_kit::prelude::*;
use gpui_kit::{Context, Div, FontWeight, SharedString, Window, div};
use hopline_core::{Invite, PairRequest, TransferDirection};

use super::Shell;
use super::button::spring_button;
use super::parts::stable_key;
use crate::scale::{around_text, ui};
use crate::{format, motion};

const EXIT_DURATION: Duration = Duration::from_millis(600);

#[derive(Clone, PartialEq)]
enum Content {
    Invite(Invite),
    PairRequest(PairRequest),
}

pub struct Banner {
    key: u64,
    content: Content,
    is_leaving: bool,
}

impl Content {
    fn key(&self) -> u64 {
        match self {
            Self::Invite(invite) => stable_key(&invite.id),
            Self::PairRequest(request) => stable_key(&request.device_id),
        }
    }

    fn title(&self) -> String {
        match self {
            Self::PairRequest(request) => format!("{} хочет подключиться", request.name),
            Self::Invite(invite) if invite.text_preview.is_some() => {
                format!("{} отправляет текст", invite.sender)
            }
            Self::Invite(invite) => {
                let what = match invite.file_names.as_slice() {
                    [only] => only.clone(),
                    _ => format::files(invite.file_count as usize),
                };
                format!("{} отправляет {what}", invite.sender)
            }
        }
    }

    fn detail(&self) -> String {
        match self {
            Self::PairRequest(request) => {
                format!("На другом экране должен быть код {}", request.code)
            }
            Self::Invite(invite) => match &invite.text_preview {
                Some(preview) => format::first_line(preview),
                None => format::bytes(invite.total_bytes),
            },
        }
    }
}

impl Shell {
    pub(super) fn refresh_banners(&mut self, cx: &mut Context<Self>) {
        let snapshot = &self.session.read(cx).snapshot;
        let requests = snapshot.pair_requests.iter().cloned();
        let invites = snapshot.invites.iter().cloned();
        let current: Vec<_> = requests
            .map(Content::PairRequest)
            .chain(invites.map(Content::Invite))
            .collect();

        for banner in &mut self.banners {
            let is_current = current.iter().any(|content| content.key() == banner.key);
            if !is_current && !banner.is_leaving {
                remove_after_exit(banner.key, cx);
            }
            banner.is_leaving = !is_current;
        }
        for content in current {
            let key = content.key();
            match self.banners.iter_mut().find(|banner| banner.key == key) {
                Some(banner) => banner.content = content,
                None => self.banners.push(Banner {
                    key,
                    content,
                    is_leaving: false,
                }),
            }
        }
    }

    pub(super) fn banner_list(&self, window: &mut Window, cx: &mut Context<Self>) -> Option<Div> {
        if self.banners.is_empty() {
            return None;
        }
        let banners: Vec<_> = self
            .banners
            .iter()
            .map(|banner| {
                let id = ("banner", banner.key);
                let progress =
                    motion::presence(id, !banner.is_leaving, motion::SPATIAL, window, cx);
                let body = self.banner_body(banner, cx).opacity(progress.clamp(0., 1.));
                MotionReveal::new(
                    ("banner-reveal", banner.key),
                    progress,
                    div()
                        .w_full()
                        .px_3()
                        .pb(ui(10., cx))
                        .child(body)
                        .into_any_element(),
                )
            })
            .collect();
        Some(v_flex().flex_shrink_0().children(banners))
    }

    fn banner_body(&self, banner: &Banner, cx: &mut Context<Self>) -> Div {
        let icon = match banner.content {
            Content::Invite(_) => IconName::ArrowDown,
            Content::PairRequest(_) => IconName::Plus,
        };
        h_flex()
            .w_full()
            .min_h(around_text(52., cx))
            .pl_4()
            .pr_2()
            .py_2()
            .gap_3()
            .rounded(ui(16., cx))
            .bg(cx.theme().group_box)
            .text_color(cx.theme().group_box_foreground)
            .child(Icon::new(icon).size(ui(20., cx)))
            .child(
                h_flex()
                    .flex_1()
                    .min_w_0()
                    .flex_wrap()
                    .gap_x_2()
                    .child(
                        div()
                            .max_w_full()
                            .truncate()
                            .font_weight(FontWeight::BOLD)
                            .child(banner.content.title()),
                    )
                    .child(div().max_w_full().truncate().child(banner.content.detail())),
            )
            .children(self.banner_actions(banner, cx))
    }

    fn banner_actions(&self, banner: &Banner, cx: &mut Context<Self>) -> [impl IntoElement; 2] {
        let (accept, decline): (SharedString, SharedString) = match banner.content {
            Content::Invite(_) => ("Принять".into(), "Отклонить".into()),
            Content::PairRequest(_) => ("Совпадает".into(), "Отклонить".into()),
        };
        let (accepted, declined) = (banner.content.clone(), banner.content.clone());
        [
            spring_button(("decline", banner.key), 36., |button| {
                button
                    .ghost()
                    .text_color(cx.theme().group_box_foreground)
                    .label(decline)
                    .on_click(cx.listener(move |this, _, _, cx| this.answer(&declined, false, cx)))
            }),
            spring_button(("accept", banner.key), 36., |button| {
                button
                    .info()
                    .label(accept)
                    .on_click(cx.listener(move |this, _, _, cx| this.answer(&accepted, true, cx)))
            }),
        ]
    }

    fn answer(&mut self, content: &Content, accept: bool, cx: &mut Context<Self>) {
        match content {
            Content::Invite(invite) => {
                self.answer_invite(invite.id.clone(), accept, cx);
                if accept {
                    self.show_tab(TransferDirection::Incoming, cx);
                }
            }
            Content::PairRequest(request) if accept => self.pair(request.device_id.clone(), cx),
            Content::PairRequest(request) => self.decline_pairing(request.device_id.clone(), cx),
        }
    }
}

fn remove_after_exit(key: u64, cx: &mut Context<Shell>) {
    cx.spawn(async move |this, cx| {
        cx.background_executor().timer(EXIT_DURATION).await;
        let _ = this.update(cx, |this, cx| {
            this.banners
                .retain(|banner| banner.key != key || !banner.is_leaving);
            cx.notify();
        });
    })
    .detach();
}
