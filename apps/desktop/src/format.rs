use hopline_core::{Transfer, TransferDirection, TransferState};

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

pub fn status(transfer: &Transfer) -> String {
    match transfer.state {
        TransferState::Preparing => "Подготовка".into(),
        TransferState::WaitingForDevice => "Устройство не в сети, отправим позже".into(),
        TransferState::WaitingForAccept => "Ждём подтверждения".into(),
        TransferState::Transferring => format!(
            "{} из {}",
            bytes(transfer.done_bytes),
            bytes(transfer.total_bytes)
        ),
        TransferState::Completed => match transfer.direction {
            TransferDirection::Outgoing => format!("Доставлено · {}", bytes(transfer.total_bytes)),
            TransferDirection::Incoming => format!("Получено · {}", bytes(transfer.total_bytes)),
        },
        TransferState::Declined => "Отклонено".into(),
        TransferState::Expired => "Время ожидания истекло".into(),
        TransferState::Failed => match &transfer.error {
            Some(error) => format!("Ошибка: {error}"),
            None => "Ошибка".into(),
        },
        TransferState::Cancelled => "Отменено".into(),
    }
}

pub fn percent(transfer: &Transfer) -> f32 {
    match transfer.total_bytes {
        0 => 0.0,
        total => (transfer.done_bytes as f32 / total as f32 * 100.0).min(100.0),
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
}
