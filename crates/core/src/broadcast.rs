use std::path::PathBuf;
use std::sync::atomic::{AtomicU32, Ordering};
use std::sync::{Arc, Mutex, MutexGuard, PoisonError};
use std::time::Duration;

use agent::config::AgentConfig;
use agent::metadata::{Prepared, prepare_paths};
use anyhow::{Context, Result, anyhow, ensure};
use engine::{AddrInfoOptions, EventEmitter, SendOptions, SendResult};

use crate::model::Broadcast;

const STOP_TIMEOUT: Duration = Duration::from_secs(5);

#[derive(Default)]
pub(crate) struct Broadcaster {
    current: Mutex<Option<Session>>,
    last_id: AtomicU32,
}

struct Session {
    id: u32,
    file_names: Vec<String>,
    total_bytes: u64,
    audience: Arc<Audience>,
    share: Option<SendResult>,
}

#[derive(Default)]
struct Audience {
    active: AtomicU32,
}

impl Broadcaster {
    pub(crate) async fn start(&self, config: &AgentConfig, paths: Vec<PathBuf>) -> Result<String> {
        let prepared = tokio::task::spawn_blocking(move || {
            let base = std::env::current_dir().unwrap_or_default();
            prepare_paths(&paths, &base, None)
        })
        .await
        .context("prepare the files")??;
        let audience = Arc::new(Audience::default());
        let id = self.reserve(&prepared, audience.clone())?;
        let share = share(config, prepared, audience).await;
        match share {
            Ok(share) => {
                let code = share.ticket.clone();
                match self.publish(id, share) {
                    None => Ok(code),
                    Some(unwanted) => {
                        close(unwanted).await;
                        Err(anyhow!("the broadcast was stopped"))
                    }
                }
            }
            Err(error) => {
                self.take(|session| session.id == id);
                Err(error)
            }
        }
    }

    pub(crate) async fn stop(&self) {
        let stopped = self.take(|_| true);
        if let Some(share) = stopped.and_then(|session| session.share) {
            close(share).await;
        }
    }

    pub(crate) fn state(&self) -> Option<Broadcast> {
        self.lock().as_ref().map(|session| Broadcast {
            code: session.share.as_ref().map(|share| share.ticket.clone()),
            file_names: session.file_names.clone(),
            total_bytes: session.total_bytes,
            downloads: session.share.as_ref().map_or(0, |share| {
                u32::try_from(share.completed_peers()).unwrap_or(u32::MAX)
            }),
            active: session.audience.active.load(Ordering::Relaxed),
        })
    }

    fn reserve(&self, prepared: &Prepared, audience: Arc<Audience>) -> Result<u32> {
        let mut current = self.lock();
        ensure!(current.is_none(), "another broadcast is already running");
        let id = self.last_id.fetch_add(1, Ordering::Relaxed) + 1;
        *current = Some(Session {
            id,
            file_names: prepared.file_names.clone(),
            total_bytes: prepared.total_size,
            audience,
            share: None,
        });
        Ok(id)
    }

    fn publish(&self, id: u32, share: SendResult) -> Option<SendResult> {
        let mut current = self.lock();
        match current.as_mut().filter(|session| session.id == id) {
            Some(session) => {
                session.share = Some(share);
                None
            }
            None => Some(share),
        }
    }

    fn take(&self, is_wanted: impl FnOnce(&Session) -> bool) -> Option<Session> {
        let mut current = self.lock();
        current.take_if(|session| is_wanted(session))
    }

    fn lock(&self) -> MutexGuard<'_, Option<Session>> {
        self.current.lock().unwrap_or_else(PoisonError::into_inner)
    }
}

async fn share(
    config: &AgentConfig,
    prepared: Prepared,
    audience: Arc<Audience>,
) -> Result<SendResult> {
    let options = SendOptions {
        relay_mode: engine::build_relay_mode(config.relay.clone())
            .map_err(|error| anyhow!("invalid relay settings: {error}"))?,
        discovery_mode: engine::build_discovery_mode(config.discovery.clone())
            .map_err(|error| anyhow!("invalid discovery settings: {error}"))?,
        ticket_type: AddrInfoOptions::RelayAndAddresses,
        ..SendOptions::default()
    };
    let events: engine::AppHandle = Some(audience);
    engine::start_share_items(prepared.paths, options, &events, Some(prepared.metadata)).await
}

async fn close(share: SendResult) {
    match tokio::time::timeout(STOP_TIMEOUT, share.router.shutdown()).await {
        Ok(Ok(())) => {}
        Ok(Err(error)) => tracing::warn!(%error, "the broadcast did not stop cleanly"),
        Err(_) => tracing::warn!("the broadcast is slow to stop"),
    }
    share.router.endpoint().close().await;
}

impl EventEmitter for Audience {
    fn emit_event(&self, _: &str) -> Result<(), String> {
        Ok(())
    }

    fn emit_event_with_payload(&self, name: &str, payload: &str) -> Result<(), String> {
        if name == "active-connection-count" {
            let active = payload.trim().parse().map_err(|_| payload.to_owned())?;
            self.active.store(active, Ordering::Relaxed);
        }
        Ok(())
    }
}
