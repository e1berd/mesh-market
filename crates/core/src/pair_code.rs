const ALPHABET: &[u8; 32] = b"ABCDEFGHIJKLMNOPQRSTUVWXYZ234567";
const GROUPS: usize = 3;
const GROUP_LENGTH: usize = 4;

pub(crate) fn between(one: &str, other: &str) -> String {
    let mut ids = [one.to_ascii_lowercase(), other.to_ascii_lowercase()];
    ids.sort();
    let digest = blake3::hash(ids.join(":").as_bytes());
    digest.as_bytes()[..GROUPS * GROUP_LENGTH]
        .chunks(GROUP_LENGTH)
        .map(|group| {
            group
                .iter()
                .map(|byte| ALPHABET[usize::from(*byte) % ALPHABET.len()] as char)
                .collect::<String>()
        })
        .collect::<Vec<_>>()
        .join("-")
}

#[cfg(test)]
mod tests {
    use super::between;

    #[test]
    fn both_devices_see_the_same_code() {
        assert_eq!(between("AA11", "bb22"), between("BB22", "aa11"));
    }

    #[test]
    fn another_device_changes_the_code() {
        assert_ne!(between("aa11", "bb22"), between("aa11", "bb23"));
    }
}
