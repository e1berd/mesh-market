use std::collections::{HashMap, HashSet};
use std::sync::{Arc, Weak};
use std::time::{Duration, Instant};

use agent::AgentService;
use tokio::sync::watch;
use tokio::time::{MissedTickBehavior, interval};

use crate::broadcast::Broadcaster;
use crate::model::{Device, Identity, NearbyDevice, PairRequest, Snapshot, Transfer};
use crate::pace::Pace;

const REFRESH_INTERVAL: Duration = Duration::from_secs(1);
const PROGRESS_INTERVAL: Duration = Duration::from_millis(100);

pub(crate) async fn capture(service: &AgentService, broadcaster: &Broadcaster) -> Snapshot {
    let devices = service.list_devices().unwrap_or_else(|error| {
        tracing::warn!(%error, "paired devices are unavailable");
        Vec::new()
    });
    let requests = service.pair_requests();
    let requested: HashSet<String> = requests
        .sent
        .into_iter()
        .filter(|request| !request.declined)
        .map(|request| request.endpoint_id.to_lowercase())
        .collect();

    let me: Identity = service.identity().into();
    let paired_nearby: HashSet<String> = service
        .paired_nearby()
        .await
        .into_iter()
        .map(|id| id.to_lowercase())
        .collect();

    Snapshot {
        devices: devices
            .into_iter()
            .filter(|device| device.pairing_status.is_active())
            .map(|device| {
                let is_nearby = paired_nearby.contains(&device.endpoint_id.to_lowercase());
                Device::new(device, is_nearby)
            })
            .collect(),
        nearby: service
            .list_nearby()
            .await
            .into_iter()
            .filter_map(|device| {
                let is_requested = requested.contains(&device.endpoint_id.to_lowercase());
                NearbyDevice::new(&me.id, device, is_requested)
            })
            .collect(),
        pair_requests: requests
            .incoming
            .into_iter()
            .map(|request| PairRequest::new(&me.id, request))
            .collect(),
        invites: service
            .list_incoming()
            .into_iter()
            .map(Into::into)
            .collect(),
        transfers: newest_first(service),
        broadcast: broadcaster.state(),
        me,
    }
}

fn newest_first(service: &AgentService) -> Vec<Transfer> {
    let mut texts: HashMap<_, _> = service
        .messages()
        .list(None)
        .into_iter()
        .filter_map(|message| Some((message.transfer_id?, message.text)))
        .collect();
    let mut records = service.registry().list(None, None);
    records.sort_by_key(|record| std::cmp::Reverse(record.created_at_ms));
    records
        .into_iter()
        .map(|record| {
            let text = texts.remove(&record.id);
            Transfer {
                text,
                ..record.into()
            }
        })
        .collect()
}

pub(crate) async fn publish(
    service: Weak<AgentService>,
    broadcaster: Arc<Broadcaster>,
    sender: Arc<watch::Sender<Snapshot>>,
) {
    let Some(mut activity) = service.upgrade().map(|it| it.registry().subscribe()) else {
        return;
    };
    let mut pace = Pace::default();
    let mut refresh = interval(REFRESH_INTERVAL);
    refresh.set_missed_tick_behavior(MissedTickBehavior::Delay);

    loop {
        tokio::select! {
            _ = refresh.tick() => {}
            changed = activity.changed() => {
                if changed.is_err() {
                    return;
                }
                tokio::time::sleep(PROGRESS_INTERVAL).await;
            }
        }
        let Some(service) = service.upgrade() else {
            return;
        };
        let mut next = capture(&service, &broadcaster).await;
        pace.annotate(&mut next.transfers, Instant::now());
        sender.send_if_modified(|current| {
            let is_changed = *current != next;
            if is_changed {
                *current = next;
            }
            is_changed
        });
    }
}
