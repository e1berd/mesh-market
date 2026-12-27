use std::collections::HashMap;
use std::time::{Duration, Instant};

use hopline_core::{Transfer, TransferState};

const SAMPLE_INTERVAL: Duration = Duration::from_millis(500);
const NEW_SAMPLE_WEIGHT: f64 = 0.3;

struct Meter {
    bytes: u64,
    measured_at: Instant,
    bytes_per_second: Option<f64>,
}

#[derive(Default)]
pub struct SpeedMeters(HashMap<String, Meter>);

impl SpeedMeters {
    pub fn update(&mut self, transfers: &[Transfer], now: Instant) {
        let running: Vec<_> = transfers
            .iter()
            .filter(|transfer| transfer.state == TransferState::Transferring)
            .collect();
        self.0
            .retain(|id, _| running.iter().any(|transfer| transfer.id == *id));
        for transfer in running {
            self.0
                .entry(transfer.id.clone())
                .or_insert(Meter {
                    bytes: transfer.done_bytes,
                    measured_at: now,
                    bytes_per_second: None,
                })
                .measure(transfer.done_bytes, now);
        }
    }

    pub fn remaining(&self, transfer: &Transfer) -> Option<Duration> {
        let speed = self.0.get(&transfer.id)?.bytes_per_second?;
        let left = transfer.total_bytes.saturating_sub(transfer.done_bytes);
        (speed >= 1.).then(|| Duration::from_secs_f64(left as f64 / speed))
    }
}

impl Meter {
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
    use hopline_core::TransferDirection;

    fn transfer(done_bytes: u64) -> Transfer {
        Transfer {
            id: "film".into(),
            direction: TransferDirection::Outgoing,
            state: TransferState::Transferring,
            peer_id: None,
            peer: String::new(),
            file_names: Vec::new(),
            total_bytes: 1_000,
            done_bytes,
            updated_at_ms: 0,
            saved_paths: Vec::new(),
            error: None,
        }
    }

    #[test]
    fn estimates_the_time_left_from_the_measured_speed() {
        let (start, mut meters) = (Instant::now(), SpeedMeters::default());
        meters.update(&[transfer(0)], start);
        assert_eq!(meters.remaining(&transfer(0)), None);
        meters.update(&[transfer(200)], start + Duration::from_secs(1));
        assert_eq!(
            meters.remaining(&transfer(200)),
            Some(Duration::from_secs(4))
        );
    }
}
