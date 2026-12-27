use std::time::Duration;

use hopline_core::{Broadcast, Transfer, TransferDirection, TransferState};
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

pub fn peer(transfer: &Transfer) -> String {
    if transfer.is_by_code && transfer.peer.is_empty() {
        "По коду".into()
    } else {
        transfer.peer.clone()
    }
}

pub fn shortened(code: &str) -> String {
    const HEAD: usize = 11;
    const TAIL: usize = 8;
    let count = code.chars().count();
    if count <= HEAD + TAIL + 1 {
        return code.to_owned();
    }
    let head: String = code.chars().take(HEAD).collect();
    let tail: String = code.chars().skip(count - TAIL).collect();
    format!("{head}…{tail}")
}

pub fn first_line(text: &str) -> String {
    const SHOWN_CHARS: usize = 120;
    let line = text.trim().lines().next().unwrap_or_default();
    line.chars().take(SHOWN_CHARS).collect()
}

pub fn status(transfer: &Transfer) -> String {
    match transfer.state {
        TransferState::Preparing => "Подготовка".into(),
        TransferState::WaitingForDevice => "Ждёт устройство".into(),
        TransferState::WaitingForAccept => "Ждёт согласия".into(),
        TransferState::Transferring => {
            let percent = format!("{:.0}%", (progress(transfer) * 100.).floor());
            match transfer.remaining() {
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

pub fn broadcast_status(broadcast: &Broadcast) -> String {
    match (&broadcast.code, broadcast.downloads) {
        (None, _) => "Готовим код".into(),
        (Some(_), 0) => "Раздаётся".into(),
        (Some(_), downloads) => format!("Раздаётся, скачали {downloads}"),
    }
}

pub fn heading(transfer: &Transfer) -> &'static str {
    let is_sending = transfer.direction == TransferDirection::Outgoing;
    match transfer.state {
        TransferState::Preparing => "Готовим",
        TransferState::WaitingForDevice => "Ждём устройство",
        TransferState::WaitingForAccept => "Ждём согласия",
        TransferState::Transferring if is_sending => "Отправляем",
        TransferState::Transferring => "Получаем",
        TransferState::Completed if is_sending => "Отправлено",
        TransferState::Completed => "Получено",
        TransferState::Declined => "Отклонено",
        TransferState::Expired => "Время истекло",
        TransferState::Failed => "Не получилось",
        TransferState::Cancelled => "Отменено",
    }
}

pub struct Summary {
    pub lead: String,
    pub detail: Option<String>,
}

pub fn summary(transfer: &Transfer) -> Summary {
    let total = bytes(transfer.total_bytes);
    let whole = if transfer.is_text {
        "Текстовое сообщение".into()
    } else {
        format!("{}, {total}", files(transfer.file_names.len()))
    };
    if transfer.state == TransferState::Transferring {
        let done = format!("{} из {total}", bytes(transfer.done_bytes));
        return Summary {
            lead: match transfer.remaining() {
                Some(left) => format!("Осталось {}", exact_duration(left)),
                None => "Считаем время".into(),
            },
            detail: Some(match transfer.bytes_per_second {
                Some(speed) => format!("{done}, {}/с", bytes(speed)),
                None => done,
            }),
        };
    }
    let took = transfer.took_ms.map(Duration::from_millis);
    Summary {
        lead: whole,
        detail: match transfer.state {
            TransferState::Completed => took.map(|took| format!("За {}", exact_duration(took))),
            _ => transfer.error.clone(),
        },
    }
}

fn exact_duration(time: Duration) -> String {
    let seconds = time.as_secs_f64().round().max(1.) as u64;
    match (seconds / 3600, seconds / 60 % 60, seconds % 60) {
        (0, 0, seconds) => format!("{seconds} с"),
        (0, minutes, 0) => format!("{minutes} мин"),
        (0, minutes, seconds) => format!("{minutes} мин {seconds} с"),
        (hours, minutes, _) => format!("{hours} ч {minutes} мин"),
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
    fn spells_out_exact_durations() {
        assert_eq!(exact_duration(Duration::from_millis(200)), "1 с");
        assert_eq!(exact_duration(Duration::from_secs(108)), "1 мин 48 с");
        assert_eq!(exact_duration(Duration::from_secs(120)), "2 мин");
        assert_eq!(exact_duration(Duration::from_secs(7_260)), "2 ч 1 мин");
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
