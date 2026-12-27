use std::time::Duration;

use agent::inbound::PendingInvite;
use agent::pairing::PairRequest as AgentPairRequest;
use agent::registry::{Direction, TransferKind, TransferRecord, TransferStatus};
use engine::{DeviceInfo, NearbyDevice as EngineNearbyDevice, PairedDeviceInfo};

use crate::pair_code;

pub const MAX_TEXT_BYTES: usize = engine::MAX_MESSAGE_BYTES;

#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub enum DeviceKind {
    Phone,
    #[default]
    Computer,
}

impl DeviceKind {
    fn from_os(os: &str) -> Self {
        match os.to_ascii_lowercase().as_str() {
            "android" | "ios" | "ipados" => Self::Phone,
            _ => Self::Computer,
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq, Default)]
pub struct Identity {
    pub id: String,
    pub name: String,
    pub kind: DeviceKind,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Device {
    pub id: String,
    pub name: String,
    pub kind: DeviceKind,
    pub online: bool,
    pub nearby: bool,
    pub trusted: bool,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct NearbyDevice {
    pub id: String,
    pub name: String,
    pub code: String,
    pub kind: DeviceKind,
    pub requested: bool,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct PairRequest {
    pub device_id: String,
    pub name: String,
    pub code: String,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Invite {
    pub id: String,
    pub device_id: String,
    pub sender: String,
    pub file_count: u32,
    pub file_names: Vec<String>,
    pub total_bytes: u64,
    pub text_preview: Option<String>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum TransferDirection {
    Outgoing,
    Incoming,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum TransferState {
    Preparing,
    WaitingForDevice,
    WaitingForAccept,
    Transferring,
    Completed,
    Declined,
    Expired,
    Failed,
    Cancelled,
}

impl TransferState {
    pub fn is_finished(self) -> bool {
        matches!(
            self,
            Self::Completed | Self::Declined | Self::Expired | Self::Failed | Self::Cancelled
        )
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Transfer {
    pub id: String,
    pub direction: TransferDirection,
    pub state: TransferState,
    pub peer_id: Option<String>,
    pub peer: String,
    pub is_by_code: bool,
    pub is_text: bool,
    pub text: Option<String>,
    pub file_names: Vec<String>,
    pub total_bytes: u64,
    pub done_bytes: u64,
    pub bytes_per_second: Option<u64>,
    pub took_ms: Option<u64>,
    pub updated_at_ms: u64,
    pub saved_paths: Vec<String>,
    pub error: Option<String>,
}

impl Transfer {
    pub fn remaining(&self) -> Option<Duration> {
        let speed = self.bytes_per_second.filter(|speed| *speed > 0)?;
        let left = self.total_bytes.saturating_sub(self.done_bytes);
        Some(Duration::from_secs_f64(left as f64 / speed as f64))
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Broadcast {
    pub code: Option<String>,
    pub file_names: Vec<String>,
    pub total_bytes: u64,
    pub downloads: u32,
    pub active: u32,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum PairOutcome {
    Requested,
    Paired,
    Unreachable,
}

#[derive(Debug, Clone, PartialEq, Eq, Default)]
pub struct Snapshot {
    pub me: Identity,
    pub devices: Vec<Device>,
    pub nearby: Vec<NearbyDevice>,
    pub pair_requests: Vec<PairRequest>,
    pub invites: Vec<Invite>,
    pub transfers: Vec<Transfer>,
    pub broadcast: Option<Broadcast>,
}

impl From<DeviceInfo> for Identity {
    fn from(info: DeviceInfo) -> Self {
        Self {
            kind: DeviceKind::from_os(&info.os),
            id: info.endpoint_id,
            name: info.display_name,
        }
    }
}

impl Device {
    pub(crate) fn new(info: PairedDeviceInfo, nearby: bool) -> Self {
        Self {
            kind: DeviceKind::from_os(&info.os),
            id: info.endpoint_id,
            name: info.display_name,
            online: info.online,
            nearby,
            trusted: info.trusted,
        }
    }
}

impl NearbyDevice {
    pub(crate) fn new(me: &str, device: EngineNearbyDevice, requested: bool) -> Option<Self> {
        Some(Self {
            name: device.display_name?,
            code: pair_code::between(me, &device.endpoint_id),
            kind: DeviceKind::from_os(device.os.as_deref().unwrap_or_default()),
            id: device.endpoint_id,
            requested,
        })
    }
}

impl PairRequest {
    pub(crate) fn new(me: &str, request: AgentPairRequest) -> Self {
        Self {
            code: pair_code::between(me, &request.endpoint_id),
            device_id: request.endpoint_id,
            name: request.sender_name,
        }
    }
}

impl From<PendingInvite> for Invite {
    fn from(invite: PendingInvite) -> Self {
        Self {
            id: invite.invite_id,
            device_id: invite.endpoint_id,
            sender: invite.sender_name,
            file_count: invite.file_count,
            file_names: invite.file_names,
            total_bytes: invite.total_size,
            text_preview: invite.text_preview,
        }
    }
}

impl From<TransferStatus> for TransferState {
    fn from(status: TransferStatus) -> Self {
        match status {
            TransferStatus::Queued | TransferStatus::Starting => Self::Preparing,
            TransferStatus::WaitingForDevice => Self::WaitingForDevice,
            TransferStatus::WaitingForAccept | TransferStatus::WaitingForDownload => {
                Self::WaitingForAccept
            }
            TransferStatus::Transferring => Self::Transferring,
            TransferStatus::Delivered | TransferStatus::Received => Self::Completed,
            TransferStatus::Declined => Self::Declined,
            TransferStatus::Expired => Self::Expired,
            TransferStatus::Unreachable | TransferStatus::Failed => Self::Failed,
            TransferStatus::Cancelled => Self::Cancelled,
        }
    }
}

impl From<TransferRecord> for Transfer {
    fn from(record: TransferRecord) -> Self {
        let (peer_id, peer) = match record.peer {
            Some(peer) => (peer.endpoint_id, peer.name.unwrap_or_default()),
            None => (None, String::new()),
        };
        Self {
            id: record.id,
            direction: match record.direction {
                Direction::Outbound => TransferDirection::Outgoing,
                Direction::Inbound => TransferDirection::Incoming,
            },
            state: record.status.into(),
            peer_id,
            peer,
            is_by_code: record.kind == TransferKind::Ticket,
            is_text: record.message,
            text: None,
            file_names: record.file_names,
            total_bytes: record.total_bytes,
            done_bytes: record.bytes_done,
            bytes_per_second: None,
            took_ms: None,
            updated_at_ms: record.updated_at_ms,
            saved_paths: record
                .saved_paths
                .iter()
                .map(|path| path.display().to_string())
                .collect(),
            error: record.error,
        }
    }
}
