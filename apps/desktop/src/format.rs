use std::time::Duration;

use hopline_core::{Transfer, TransferDirection, TransferState};
use jiff::{Timestamp, ZonedDateTime};

const UNITS: [&str; 5] = ["Б", "КБ", "МБ", "ГБ", "ТБ"];

pub fn bytes(count: u64) -> String {
    let mut value = count as f64;
    let mut unit = 0;
    while value >= 1024.0 && unit < UNITS.len() - 1 {
        value /= 1024.0;
        unit += 1;
    }
    match unit {
        0 => format!("{count} {}", UNITS[0]),
        _ => format!("{value:.1} {}", UNITS[unit]).replace('.', ","),
    }
}

pub fn files(count: usize) -> String {
    let word = match (count % 10, count % 100) {
        (1, rest) if rest != 11 => "файл",
        (2..=4, rest) if !(12..=14).contains(&rest) => "файла",
        _ => "файлов",
    };
    format!("{count} {word}")
}

pub fn title(names: &[String]) -> String {
    match names {
        [] => "Файлы".into(),
        [only] => only.clone(),
        [first, rest @ ..] => format!("{first} и ещё {}", files(rest.len())),
    }
}

pub fn status(transfer: &Transfer, remaining: Option<Duration>) -> String {
    match transfer.state {
        TransferState::Preparing => "Подготовка".into(),
        TransferState::WaitingForDevice => "Ждёт устройство".into(),
        TransferState::WaitingForAccept => "Ждёт согласия".into(),
        TransferState::Transferring => {
            let percent = format!("{:.0}%", (progress(transfer) * 100.).floor());
            match remaining {
                Some(remaining) => format!("{percent}, {}", duration(remaining)),
                None => percent,
            }
        }
        TransferState::Completed => {
            let result = match transfer.direction {
                TransferDirection::Outgoing => "Доставлено",
                TransferDirection::Incoming => "Получено",
            };
            format!(
                "{result}, {}",
                moment(transfer.updated_at_ms, &ZonedDateTime::now())
            )
        }
        TransferState::Declined => "Отклонено".into(),
        TransferState::Expired => "Время истекло".into(),
        TransferState::Failed => "Ошибка".into(),
        TransferState::Cancelled => "Отменено".into(),
    }
}

fn duration(left: Duration) -> String {
    match left.as_secs() {
        seconds @ 0..60 => format!("{} с", seconds.max(1)),
        seconds @ 60..3600 => format!("{} мин", seconds.div_ceil(60)),
        seconds => format!("{} ч", seconds.div_ceil(3600)),
    }
}

fn moment(at_ms: u64, now: &ZonedDateTime) -> String {
    let Ok(timestamp) = Timestamp::from_millisecond(at_ms as i64) else {
        return String::new();
    };
    let at = timestamp.to_zoned_datetime(now.time_zone().clone());
    if at.date() == now.date() {
        at.strftime("%H:%M").to_string()
    } else if at.date().tomorrow().is_ok_and(|next| next == now.date()) {
        "вчера".into()
    } else {
        at.strftime("%d.%m.%Y").to_string()
    }
}

pub fn progress(transfer: &Transfer) -> f32 {
    match transfer.total_bytes {
        0 => 0.0,
        total => (transfer.done_bytes as f64 / total as f64).min(1.0) as f32,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn declines_the_word_file() {
        assert_eq!(files(1), "1 файл");
        assert_eq!(files(3), "3 файла");
        assert_eq!(files(11), "11 файлов");
        assert_eq!(files(12), "12 файлов");
        assert_eq!(files(21), "21 файл");
    }

    #[test]
    fn scales_bytes() {
        assert_eq!(bytes(512), "512 Б");
        assert_eq!(bytes(1536), "1,5 КБ");
    }

    #[test]
    fn rounds_the_time_left_up() {
        assert_eq!(duration(Duration::from_millis(200)), "1 с");
        assert_eq!(duration(Duration::from_secs(61)), "2 мин");
        assert_eq!(duration(Duration::from_secs(3601)), "2 ч");
    }

    #[test]
    fn names_recent_days() {
        let now: ZonedDateTime = "2026-03-01T09:30:00[UTC]".parse().unwrap();
        let hours_ago = |hours: i64| (now.timestamp().as_second() - hours * 3600) as u64 * 1000;
        assert_eq!(moment(hours_ago(1), &now), "08:30");
        assert_eq!(moment(hours_ago(12), &now), "вчера");
        assert_eq!(moment(hours_ago(72), &now), "26.02.2026");
    }
}
