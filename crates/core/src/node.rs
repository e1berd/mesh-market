use std::io::ErrorKind;
use std::path::PathBuf;
use std::sync::Arc;

use agent::approver::DenyAll;
use agent::config::AgentConfig;
use agent::lock::NodeLock;
use agent::pairing::PairOutcome as AgentPairOutcome;
use agent::service::default_agent_name;
use agent::{AgentOptions, AgentService};
use anyhow::{Context, Result, bail};
use tokio::sync::watch;
use tokio::task::JoinHandle;

use crate::broadcast::Broadcaster;
use crate::model::{PairOutcome, Snapshot};
use crate::snapshot;

const PAIRING_WINDOW_SECS: u64 = 300;
const CODE_DIRECTORY: &str = "По коду";

#[derive(Debug, Clone)]
pub struct NodeConfig {
    pub data_dir: PathBuf,
    pub receive_dir: PathBuf,
    pub default_name: Option<String>,
}

pub struct Hopline {
    service: Arc<AgentService>,
    broadcaster: Arc<Broadcaster>,
    snapshots: Arc<watch::Sender<Snapshot>>,
    publisher: JoinHandle<()>,
    _lock: NodeLock,
}

impl Hopline {
    pub async fn start(config: NodeConfig) -> Result<Self> {
        let temp_dir = agent::paths::temp_path(&config.data_dir);
        for dir in [&config.data_dir, &config.receive_dir, &temp_dir] {
            std::fs::create_dir_all(dir).with_context(|| format!("create {}", dir.display()))?;
        }
        let lock = NodeLock::acquire(&config.data_dir)?;
        let _ = engine::storage::TEMP_DIR.set(temp_dir);

        let service = AgentService::start(AgentOptions {
            data_dir: config.data_dir,
            config: AgentConfig {
                receive_dir: Some(config.receive_dir),
                ..AgentConfig::default()
            },
            allow_agent_pairing: false,
            discoverable_override: false,
            approver: Arc::new(DenyAll),
        })
        .await?;
        if service.identity().display_name == default_agent_name() {
            let name = config
                .default_name
                .unwrap_or_else(engine::default_display_name);
            service.rename(&name)?;
        }

        let broadcaster = Arc::new(Broadcaster::default());
        let (sender, _) = watch::channel(snapshot::capture(&service, &broadcaster).await);
        let snapshots = Arc::new(sender);
        let publisher = tokio::spawn(snapshot::publish(
            Arc::downgrade(&service),
            broadcaster.clone(),
            snapshots.clone(),
        ));

        Ok(Self {
            service,
            broadcaster,
            snapshots,
            publisher,
            _lock: lock,
        })
    }

    pub fn snapshot(&self) -> Snapshot {
        self.snapshots.borrow().clone()
    }

    pub fn subscribe(&self) -> watch::Receiver<Snapshot> {
        self.snapshots.subscribe()
    }

    pub fn rename(&self, name: &str) -> Result<()> {
        self.service.rename(name).map(drop)
    }

    pub async fn open_pairing(&self) -> Result<String> {
        self.service.host_pairing(Some(PAIRING_WINDOW_SECS)).await
    }

    pub async fn close_pairing(&self) {
        self.service.stop_host_pairing().await;
    }

    pub async fn join(&self, code: &str) -> Result<()> {
        self.service.join(code).await
    }

    pub async fn pair_nearby(&self, device_id: &str) -> Result<PairOutcome> {
        let result = self.service.pair_nearby(device_id, None).await?;
        Ok(match result.outcome {
            AgentPairOutcome::Requested => PairOutcome::Requested,
            AgentPairOutcome::Accepted => PairOutcome::Paired,
            AgentPairOutcome::NotDelivered => PairOutcome::Unreachable,
        })
    }

    pub async fn decline_pairing(&self, device_id: &str) -> Result<()> {
        self.service.decline_pair_request(device_id).await.map(drop)
    }

    pub fn set_trusted(&self, device_id: &str, trusted: bool) -> Result<()> {
        self.service.trust(device_id, trusted).map(drop)
    }

    pub async fn forget(&self, device_id: &str) -> Result<()> {
        self.service.forget(device_id).await
    }

    pub async fn send_files(&self, device_id: &str, paths: Vec<PathBuf>) -> Result<String> {
        let base = self.service.data_dir().to_path_buf();
        let record = self.service.send_to_device(device_id, paths, base).await?;
        Ok(record.id)
    }

    pub async fn send_text(&self, device_id: &str, text: &str) -> Result<String> {
        let message = self.service.send_message(device_id, text).await?;
        message
            .transfer_id
            .context("the engine did not start a transfer for the text")
    }

    pub async fn accept_invite(&self, invite_id: &str) -> Result<String> {
        let record = self.service.accept_incoming(invite_id).await?;
        Ok(record.id)
    }

    pub async fn decline_invite(&self, invite_id: &str) -> Result<()> {
        self.service.decline_incoming(invite_id).await
    }

    pub async fn cancel_transfer(&self, transfer_id: &str) -> Result<()> {
        self.service.cancel_transfer(transfer_id).await.map(drop)
    }

    pub async fn start_broadcast(&self, paths: Vec<PathBuf>) -> Result<String> {
        self.broadcaster.start(self.service.config(), paths).await
    }

    pub async fn stop_broadcast(&self) {
        self.broadcaster.stop().await;
    }

    pub async fn receive_by_code(&self, code: &str) -> Result<String> {
        let code: String = code.split_whitespace().collect();
        let directory = self.new_code_directory()?;
        let record = self
            .service
            .receive_ticket_to(&code, Some(directory))
            .await?;
        Ok(record.id)
    }

    fn new_code_directory(&self) -> Result<PathBuf> {
        let parent = self
            .service
            .config()
            .receive_dir(self.service.data_dir())
            .join(CODE_DIRECTORY);
        std::fs::create_dir_all(&parent)?;
        for number in 1_u32.. {
            let directory = parent.join(number.to_string());
            match std::fs::create_dir(&directory) {
                Err(error) if error.kind() == ErrorKind::AlreadyExists => {}
                created => return Ok(created.map(|()| directory)?),
            }
        }
        bail!("there is no free directory for the download")
    }

    pub async fn shutdown(&self) -> Result<()> {
        self.publisher.abort();
        self.broadcaster.stop().await;
        self.service.shutdown().await
    }
}
