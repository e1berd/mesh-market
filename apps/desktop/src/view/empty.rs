use gpui_kit::component::button::ButtonVariants;
use gpui_kit::prelude::*;
use gpui_kit::{AnyElement, Context};
use hopline_core::TransferDirection;

use super::actions::Pick;
use super::button::spring_button;
use super::{Shell, parts};

impl Shell {
    pub(super) fn empty_table(&self, cx: &mut Context<Self>) -> AnyElement {
        if !self.search.read(cx).value().trim().is_empty() {
            return parts::empty("Ничего не найдено", "Проверьте название файла", cx)
                .into_any_element();
        }
        let snapshot = self.session.read(cx).snapshot.clone();
        if self.tab == TransferDirection::Incoming {
            let detail = "Файлы с других устройств и загрузки по коду";
            return parts::empty("Здесь появятся полученные файлы", detail, cx).into_any_element();
        }
        if !snapshot.devices.is_empty() {
            let detail = "Перетащите файлы в окно или нажмите «Файлы»";
            return parts::empty("Вы ещё ничего не отправляли", detail, cx)
                .children(self.selected.clone().map(|id| {
                    spring_button("send-first", 40., |button| {
                        button
                            .primary()
                            .px_5()
                            .label("Отправить файлы")
                            .on_click(cx.listener(move |this, _, _, cx| {
                                this.pick_and_send(id.clone(), Pick::Files, cx);
                            }))
                    })
                }))
                .into_any_element();
        }
        match snapshot.nearby.into_iter().next() {
            Some(device) => {
                let title = format!("Рядом найден {}", device.name);
                let detail =
                    "Сопрягите устройства один раз, и файлы можно будет отправлять в обе стороны";
                parts::empty(title, detail, cx)
                    .child(spring_button("pair-first", 40., |button| {
                        button
                            .primary()
                            .px_5()
                            .label("Сопрячь")
                            .on_click(cx.listener(move |this, _, window, cx| {
                                this.request_pairing(&device, window, cx)
                            }))
                    }))
                    .into_any_element()
            }
            None => parts::empty(
                "Добавьте второе устройство",
                "Откройте на нём Hopline в той же сети или сопрягите по коду",
                cx,
            )
            .child(spring_button("add-first", 40., |button| {
                button
                    .primary()
                    .px_5()
                    .label("Добавить устройство")
                    .on_click(cx.listener(|this, _, window, cx| this.open_pairing(window, cx)))
            }))
            .into_any_element(),
        }
    }
}
