use gpui_kit::component::button::ButtonVariants;
use gpui_kit::component::{Disableable, Icon, h_flex};
use gpui_kit::prelude::*;
use gpui_kit::{AnyElement, Context, FontWeight, div};
use hopline_core::NearbyDevice;

use super::Shell;
use super::button::spring_button;
use super::parts::{self, stable_key};
use crate::scale::{around_text, ui};

pub fn nearby_row(device: &NearbyDevice, cx: &mut Context<Shell>) -> AnyElement {
    let target = device.clone();
    let label = if device.requested {
        "Ждём"
    } else {
        "Сопрячь"
    };
    h_flex()
        .h(around_text(48., cx))
        .flex_shrink_0()
        .pl_3()
        .pr_1()
        .gap(ui(10., cx))
        .child(Icon::new(parts::device_icon(device.kind)).size(ui(20., cx)))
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
