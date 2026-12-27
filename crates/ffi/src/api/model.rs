use flutter_rust_bridge::frb;
pub use hopline_core::{
    Broadcast, Device, DeviceKind, Identity, Invite, NearbyDevice, PairOutcome, PairRequest,
    Snapshot, Transfer, TransferDirection, TransferState,
};

#[frb(mirror(DeviceKind))]
pub enum _DeviceKind {
    Phone,
    Computer,
}

#[frb(mirror(Identity))]
pub struct _Identity {
    pub id: String,
    pub name: String,
    pub kind: DeviceKind,
}

#[frb(mirror(Device))]
pub struct _Device {
    pub id: String,
    pub name: String,
    pub kind: DeviceKind,
    pub online: bool,
    pub nearby: bool,
    pub trusted: bool,
}

#[frb(mirror(NearbyDevice))]
pub struct _NearbyDevice {
    pub id: String,
    pub name: String,
    pub code: String,
    pub kind: DeviceKind,
    pub requested: bool,
}

#[frb(mirror(PairRequest))]
pub struct _PairRequest {
    pub device_id: String,
    pub name: String,
    pub code: String,
}

#[frb(mirror(Invite))]
pub struct _Invite {
    pub id: String,
    pub device_id: String,
    pub sender: String,
    pub file_count: u32,
    pub file_names: Vec<String>,
    pub total_bytes: u64,
    pub text_preview: Option<String>,
}

#[frb(mirror(TransferDirection))]
pub enum _TransferDirection {
    Outgoing,
    Incoming,
}

#[frb(mirror(TransferState))]
pub enum _TransferState {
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

#[frb(mirror(Transfer))]
pub struct _Transfer {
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

#[frb(mirror(Broadcast))]
pub struct _Broadcast {
    pub code: Option<String>,
    pub file_names: Vec<String>,
    pub total_bytes: u64,
    pub downloads: u32,
    pub active: u32,
}

#[frb(mirror(PairOutcome))]
pub enum _PairOutcome {
    Requested,
    Paired,
    Unreachable,
}

#[frb(mirror(Snapshot))]
pub struct _Snapshot {
    pub me: Identity,
    pub devices: Vec<Device>,
    pub nearby: Vec<NearbyDevice>,
    pub pair_requests: Vec<PairRequest>,
    pub invites: Vec<Invite>,
    pub transfers: Vec<Transfer>,
    pub broadcast: Option<Broadcast>,
}
