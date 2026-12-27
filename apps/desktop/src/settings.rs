use std::path::{Path, PathBuf};

use anyhow::Result;
use gpui_kit::{App, Global};
use serde::{Deserialize, Serialize};

const FILE_NAME: &str = "desktop.json";

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum Appearance {
    #[default]
    System,
    Light,
    Dark,
}

#[derive(Clone, Default, Serialize, Deserialize)]
#[serde(default)]
struct Stored {
    appearance: Appearance,
}

pub struct Settings {
    path: PathBuf,
    stored: Stored,
}

impl Global for Settings {}

impl Settings {
    pub fn load(data_dir: &Path) -> Self {
        let path = data_dir.join(FILE_NAME);
        let stored = std::fs::read(&path)
            .ok()
            .and_then(|bytes| serde_json::from_slice(&bytes).ok())
            .unwrap_or_default();
        Self { path, stored }
    }

    pub fn appearance(cx: &App) -> Appearance {
        cx.global::<Self>().stored.appearance
    }

    pub fn set_appearance(appearance: Appearance, cx: &mut App) {
        let settings = cx.global_mut::<Self>();
        settings.stored.appearance = appearance;
        if let Err(error) = settings.save() {
            tracing::warn!(%error, "settings are not saved");
        }
    }

    fn save(&self) -> Result<()> {
        if let Some(directory) = self.path.parent() {
            std::fs::create_dir_all(directory)?;
        }
        std::fs::write(&self.path, serde_json::to_vec_pretty(&self.stored)?)?;
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn appearance_survives_a_restart() {
        let directory = std::env::temp_dir().join(format!("hopline-{}", std::process::id()));
        let mut settings = Settings::load(&directory);
        settings.stored.appearance = Appearance::Dark;
        settings.save().unwrap();
        assert_eq!(
            Settings::load(&directory).stored.appearance,
            Appearance::Dark
        );
        std::fs::remove_dir_all(directory).unwrap();
    }
}
