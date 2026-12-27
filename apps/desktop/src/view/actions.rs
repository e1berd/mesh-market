use std::path::PathBuf;

use gpui_kit::{Context, PathPromptOptions};
use hopline_core::TransferDirection;

use super::Shell;

#[derive(Clone, Copy, PartialEq, Eq)]
pub enum Pick {
    Files,
    Folders,
}

impl Shell {
    pub(super) fn pick_and_broadcast(&mut self, pick: Pick, cx: &mut Context<Self>) {
        let selection = cx.prompt_for_paths(PathPromptOptions {
            files: pick == Pick::Files,
            directories: pick == Pick::Folders,
            multiple: true,
            prompt: Some("Раздать".into()),
        });
        cx.spawn(async move |this, cx| {
            if let Ok(Ok(Some(paths))) = selection.await {
                let _ = this.update(cx, |this, cx| this.broadcast(paths, cx));
            }
        })
        .detach();
    }

    pub(super) fn pick_and_send(&mut self, device_id: String, pick: Pick, cx: &mut Context<Self>) {
        let selection = cx.prompt_for_paths(PathPromptOptions {
            files: pick == Pick::Files,
            directories: pick == Pick::Folders,
            multiple: true,
            prompt: Some("Отправить".into()),
        });
        cx.spawn(async move |this, cx| {
            if let Ok(Ok(Some(paths))) = selection.await {
                let _ = this.update(cx, |this, cx| this.send(device_id, paths, cx));
            }
        })
        .detach();
    }

    pub(super) fn send(&mut self, device_id: String, paths: Vec<PathBuf>, cx: &mut Context<Self>) {
        self.session
            .update(cx, |session, cx| session.send(device_id, paths, cx));
        self.show_tab(TransferDirection::Outgoing, cx);
    }

    pub(super) fn set_trusted(&mut self, id: String, trusted: bool, cx: &mut Context<Self>) {
        self.session.update(cx, |session, cx| {
            session.run(
                move |node| async move { node.set_trusted(&id, trusted) },
                |_, _, _| {},
                cx,
            );
        });
    }

    pub(super) fn forget(&mut self, id: String, cx: &mut Context<Self>) {
        self.session.update(cx, |session, cx| {
            session.run(
                move |node| async move { node.forget(&id).await },
                |_, _, _| {},
                cx,
            );
        });
    }

    pub(super) fn cancel(&mut self, id: String, cx: &mut Context<Self>) {
        self.session.update(cx, |session, cx| {
            session.run(
                move |node| async move { node.cancel_transfer(&id).await },
                |_, _, _| {},
                cx,
            );
        });
    }

    pub(super) fn answer_invite(&mut self, id: String, accept: bool, cx: &mut Context<Self>) {
        self.session.update(cx, |session, cx| {
            session.run(
                move |node| async move {
                    if accept {
                        node.accept_invite(&id).await.map(drop)
                    } else {
                        node.decline_invite(&id).await
                    }
                },
                |_, _, _| {},
                cx,
            );
        });
    }

    pub(super) fn decline_pairing(&mut self, device_id: String, cx: &mut Context<Self>) {
        self.session.update(cx, |session, cx| {
            session.run(
                move |node| async move { node.decline_pairing(&device_id).await },
                |_, _, _| {},
                cx,
            );
        });
    }
}
