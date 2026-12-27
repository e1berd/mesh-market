use std::collections::HashMap;
use std::future::Future;
use std::path::PathBuf;
use std::sync::Arc;
use std::time::{Duration, Instant};

use anyhow::{Context as _, Result, anyhow};
use gpui_kit::{AppContext, AsyncApp, Context, EventEmitter, Task, WeakEntity};
use hopline_core::{Hopline, NodeConfig, Snapshot, Transfer};
use tokio::runtime::Handle;

use crate::speed::SpeedMeters;

const DATA_DIR_VARIABLE: &str = "HOPLINE_DATA_DIR";

pub enum Status {
    Starting,
    Running,
    Failed(String),
}

pub enum Notice {
    Success(String),
    Failure(String),
}

pub struct Session {
    runtime: Handle,
    node: Option<Arc<Hopline>>,
    pub status: Status,
    pub snapshot: Snapshot,
    pub pairing_code: Option<String>,
    pub receive_dir: PathBuf,
    speeds: SpeedMeters,
    sent_paths: HashMap<String, Vec<PathBuf>>,
}

impl EventEmitter<Notice> for Session {}

impl Session {
    pub fn start(runtime: Handle, config: NodeConfig, cx: &mut Context<Self>) -> Self {
        let receive_dir = config.receive_dir.clone();
        let started = runtime.spawn(Hopline::start(config));
        cx.spawn(async move |this, cx| {
            let node = started.await.map_err(anyhow::Error::from).flatten();
            Self::follow(this, node, cx).await;
        })
        .detach();

        Self {
            runtime,
            node: None,
            status: Status::Starting,
            snapshot: Snapshot::default(),
            pairing_code: None,
            receive_dir,
            speeds: SpeedMeters::default(),
            sent_paths: HashMap::new(),
        }
    }

    #[cfg(test)]
    pub fn offline(runtime: Handle, snapshot: Snapshot) -> Self {
        Self {
            runtime,
            node: None,
            status: Status::Running,
            snapshot,
            pairing_code: None,
            receive_dir: PathBuf::new(),
            speeds: SpeedMeters::default(),
            sent_paths: HashMap::new(),
        }
    }

    async fn follow(this: WeakEntity<Self>, node: Result<Hopline>, cx: &mut AsyncApp) {
        let node = match node {
            Ok(node) => Arc::new(node),
            Err(error) => {
                let _ = this.update(cx, |session, cx| {
                    session.status = Status::Failed(format!("{error:#}"));
                    cx.notify();
                });
                return;
            }
        };
        let mut snapshots = node.subscribe();
        let _ = this.update(cx, |session, _| {
            session.node = Some(node);
            session.status = Status::Running;
        });
        loop {
            let snapshot = snapshots.borrow_and_update().clone();
            let is_alive = this.update(cx, |session, cx| {
                session.speeds.update(&snapshot.transfers, Instant::now());
                session.snapshot = snapshot;
                cx.notify();
            });
            if is_alive.is_err() || snapshots.changed().await.is_err() {
                return;
            }
        }
    }

    pub fn run<F, Fut, T>(
        &self,
        action: F,
        done: impl FnOnce(&mut Self, T, &mut Context<Self>) + 'static,
        cx: &mut Context<Self>,
    ) where
        F: FnOnce(Arc<Hopline>) -> Fut,
        Fut: Future<Output = Result<T>> + Send + 'static,
        T: Send + 'static,
    {
        let Some(node) = self.node.clone() else {
            cx.emit(Notice::Failure("Узел ещё запускается".into()));
            return;
        };
        let task = self.runtime.spawn(action(node));
        cx.spawn(async move |this, cx| {
            let result = task.await.map_err(|error| anyhow!(error)).flatten();
            let _ = this.update(cx, |session, cx| match result {
                Ok(value) => {
                    done(session, value, cx);
                    cx.notify();
                }
                Err(error) => cx.emit(Notice::Failure(format!("{error:#}"))),
            });
        })
        .detach();
    }

    pub fn send(&self, device_id: String, paths: Vec<PathBuf>, cx: &mut Context<Self>) {
        let sent = paths.clone();
        self.run(
            |node| async move { node.send_files(&device_id, paths).await },
            move |session, id, _| drop(session.sent_paths.insert(id, sent)),
            cx,
        );
    }

    pub fn paths_to_resend(&self, transfer: &Transfer) -> Option<Vec<PathBuf>> {
        self.sent_paths.get(&transfer.id).cloned()
    }

    pub fn remaining(&self, transfer: &Transfer) -> Option<Duration> {
        self.speeds.remaining(transfer)
    }

    pub fn stop(&mut self, cx: &mut Context<Self>) -> Task<()> {
        let node = self.node.take();
        let runtime = self.runtime.clone();
        cx.background_spawn(async move {
            if let Some(node) = node {
                let stopped = runtime.spawn(async move { node.shutdown().await }).await;
                if let Err(error) = stopped.map_err(|error| anyhow!(error)).flatten() {
                    tracing::warn!(%error, "the node did not stop cleanly");
                }
            }
        })
    }
}

pub fn config() -> Result<NodeConfig> {
    let data_dir = match std::env::var_os(DATA_DIR_VARIABLE) {
        Some(dir) => PathBuf::from(dir),
        None => dirs::data_dir()
            .context("the data directory is unknown")?
            .join("hopline"),
    };
    let receive_dir = match std::env::var_os(DATA_DIR_VARIABLE) {
        Some(_) => data_dir.join("received"),
        None => dirs::download_dir()
            .context("the downloads directory is unknown")?
            .join("Hopline"),
    };
    Ok(NodeConfig {
        data_dir,
        receive_dir,
        default_name: Some(host_name()),
    })
}

fn host_name() -> String {
    gethostname::gethostname().to_string_lossy().into_owned()
}
