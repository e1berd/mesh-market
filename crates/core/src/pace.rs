use std::collections::HashMap;
use std::time::{Duration, Instant};

use crate::model::{Transfer, TransferState};

const SAMPLE_INTERVAL: Duration = Duration::from_millis(500);
const NEW_SAMPLE_WEIGHT: f64 = 0.3;

struct Meter {
    started_at: Instant,
    measured_at: Instant,
    bytes: u64,
    bytes_per_second: Option<f64>,
    took: Option<Duration>,
}

#[derive(Default)]
pub(crate) struct Pace(HashMap<String, Meter>);

impl Pace {
    pub(crate) fn annotate(&mut self, transfers: &mut [Transfer], now: Instant) {
        self.0
            .retain(|id, _| transfers.iter().any(|transfer| transfer.id == *id));
        for transfer in transfers {
            if transfer.state == TransferState::Transferring {
                let meter = self
                    .0
                    .entry(transfer.id.clone())
                    .or_insert_with(|| Meter::new(transfer.done_bytes, now));
                meter.measure(transfer.done_bytes, now);
                transfer.bytes_per_second = meter.bytes_per_second.map(|speed| speed as u64);
            } else if transfer.state.is_finished()
                && let Some(meter) = self.0.get_mut(&transfer.id)
            {
                let took = *meter
                    .took
                    .get_or_insert_with(|| now.duration_since(meter.started_at));
                transfer.took_ms = Some(took.as_millis() as u64);
            }
        }
    }
}

impl Meter {
    fn new(bytes: u64, now: Instant) -> Self {
        Self {
            started_at: now,
            measured_at: now,
            bytes,
            bytes_per_second: None,
            took: None,
        }
    }

    fn measure(&mut self, bytes: u64, now: Instant) {
        let elapsed = now.duration_since(self.measured_at);
        if elapsed < SAMPLE_INTERVAL {
            return;
        }
        let latest = bytes.saturating_sub(self.bytes) as f64 / elapsed.as_secs_f64();
        self.bytes_per_second = Some(match self.bytes_per_second {
            Some(average) => average + (latest - average) * NEW_SAMPLE_WEIGHT,
            None => latest,
        });
        self.bytes = bytes;
        self.measured_at = now;
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::model::TransferDirection;

    fn transfer(state: TransferState, done_bytes: u64) -> Transfer {
        Transfer {
            id: "film".into(),
            direction: TransferDirection::Outgoing,
            state,
            peer_id: None,
            peer: String::new(),
            is_by_code: false,
            is_text: false,
            text: None,
            file_names: Vec::new(),
            total_bytes: 1_000,
            done_bytes,
            bytes_per_second: None,
            took_ms: None,
            updated_at_ms: 0,
            saved_paths: Vec::new(),
            error: None,
        }
    }

    fn annotated(pace: &mut Pace, transfer: Transfer, now: Instant) -> Transfer {
        let mut transfers = [transfer];
        pace.annotate(&mut transfers, now);
        let [transfer] = transfers;
        transfer
    }

    #[test]
    fn measures_speed_and_time_left() {
        let (start, mut pace) = (Instant::now(), Pace::default());
        let first = annotated(&mut pace, transfer(TransferState::Transferring, 0), start);
        assert_eq!(first.remaining(), None);
        let later = start + Duration::from_secs(1);
        let second = annotated(&mut pace, transfer(TransferState::Transferring, 200), later);
        assert_eq!(second.bytes_per_second, Some(200));
        assert_eq!(second.remaining(), Some(Duration::from_secs(4)));
    }

    #[test]
    fn keeps_the_duration_of_a_finished_transfer() {
        let (start, mut pace) = (Instant::now(), Pace::default());
        annotated(&mut pace, transfer(TransferState::Transferring, 0), start);
        for seconds in [3, 60] {
            let now = start + Duration::from_secs(seconds);
            let done = annotated(&mut pace, transfer(TransferState::Completed, 1_000), now);
            assert_eq!(done.took_ms, Some(3_000));
        }
    }

    #[test]
    fn never_invents_a_duration_it_did_not_see() {
        let done = transfer(TransferState::Completed, 1_000);
        let done = annotated(&mut Pace::default(), done, Instant::now());
        assert_eq!(done.took_ms, None);
    }
}
