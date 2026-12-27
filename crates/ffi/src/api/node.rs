use std::path::PathBuf;

use anyhow::Result;
use flutter_rust_bridge::frb;
use hopline_core::{Hopline, NodeConfig, PairOutcome, Snapshot};

use crate::frb_generated::StreamSink;

#[frb(init)]
pub fn init_app() {
    flutter_rust_bridge::setup_default_user_utils();
}

#[frb(opaque)]
pub struct Node {
    inner: Hopline,
}

impl Node {
    pub async fn start(data_dir: String, receive_dir: String) -> Result<Node> {
        let inner = Hopline::start(NodeConfig {
            data_dir: PathBuf::from(data_dir),
            receive_dir: PathBuf::from(receive_dir),
            default_name: None,
        })
        .await?;
        Ok(Self { inner })
    }

    pub async fn watch(&self, sink: StreamSink<Snapshot>) {
        let mut snapshots = self.inner.subscribe();
        flutter_rust_bridge::spawn(async move {
            loop {
                let snapshot = snapshots.borrow_and_update().clone();
                if sink.add(snapshot).is_err() || snapshots.changed().await.is_err() {
                    break;
                }
            }
        });
    }

    pub async fn rename(&self, name: String) -> Result<()> {
        self.inner.rename(&name)
    }

    pub async fn open_pairing(&self) -> Result<String> {
        self.inner.open_pairing().await
    }

    pub async fn close_pairing(&self) {
        self.inner.close_pairing().await;
    }

    pub async fn join(&self, code: String) -> Result<()> {
        self.inner.join(&code).await
    }

    pub async fn pair_nearby(&self, device_id: String) -> Result<PairOutcome> {
        self.inner.pair_nearby(&device_id).await
    }

    pub async fn decline_pairing(&self, device_id: String) -> Result<()> {
        self.inner.decline_pairing(&device_id).await
    }

    pub async fn set_trusted(&self, device_id: String, trusted: bool) -> Result<()> {
        self.inner.set_trusted(&device_id, trusted)
    }

    pub async fn forget(&self, device_id: String) -> Result<()> {
        self.inner.forget(&device_id).await
    }

    pub async fn send_files(&self, device_id: String, paths: Vec<String>) -> Result<String> {
        let paths = paths.into_iter().map(PathBuf::from).collect();
        self.inner.send_files(&device_id, paths).await
    }

    pub async fn send_text(&self, device_id: String, text: String) -> Result<String> {
        self.inner.send_text(&device_id, &text).await
    }

    pub async fn accept_invite(&self, invite_id: String) -> Result<String> {
        self.inner.accept_invite(&invite_id).await
    }

    pub async fn decline_invite(&self, invite_id: String) -> Result<()> {
        self.inner.decline_invite(&invite_id).await
    }

    pub async fn cancel_transfer(&self, transfer_id: String) -> Result<()> {
        self.inner.cancel_transfer(&transfer_id).await
    }

    pub async fn start_broadcast(&self, paths: Vec<String>) -> Result<String> {
        let paths = paths.into_iter().map(PathBuf::from).collect();
        self.inner.start_broadcast(paths).await
    }

    pub async fn stop_broadcast(&self) {
        self.inner.stop_broadcast().await;
    }

    pub async fn receive_by_code(&self, code: String) -> Result<String> {
        self.inner.receive_by_code(&code).await
    }

    pub async fn shutdown(&self) -> Result<()> {
        self.inner.shutdown().await
    }
}
