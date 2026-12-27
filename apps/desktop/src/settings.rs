use std::path::{Path, PathBuf};

use crate::palette::{DEFAULT_HUE, HUE_STEP, Palette, Scheme};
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

pub const INTERFACE_SCALES: [u16; 6] = [80, 90, 100, 110, 125, 150];
pub const TEXT_SCALES: [u16; 5] = [85, 100, 115, 130, 150];
pub const DEFAULT_SCALE: u16 = 100;

#[derive(Clone, Copy, Debug, PartialEq, Eq, Serialize, Deserialize)]
#[serde(default)]
pub struct Preferences {
    pub appearance: Appearance,
    pub interface_scale: u16,
    pub text_scale: u16,
    pub palette: Palette,
    pub custom_hue: u16,
}

impl Default for Preferences {
    fn default() -> Self {
        Self {
            appearance: Appearance::System,
            interface_scale: DEFAULT_SCALE,
            text_scale: DEFAULT_SCALE,
            palette: Palette::Ocean,
            custom_hue: DEFAULT_HUE,
        }
    }
}

impl Preferences {
    fn within_limits(self) -> Self {
        Self {
            interface_scale: nearest(self.interface_scale, &INTERFACE_SCALES),
            text_scale: nearest(self.text_scale, &TEXT_SCALES),
            custom_hue: self.custom_hue / HUE_STEP * HUE_STEP % 360,
            ..self
        }
    }

    pub fn scheme(self) -> Scheme {
        Scheme {
            palette: self.palette,
            hue: self.custom_hue,
        }
    }

    pub fn zoomed(self, direction: Zoom) -> Self {
        let current = INTERFACE_SCALES
            .iter()
            .position(|scale| *scale == self.interface_scale)
            .unwrap_or_default();
        let next = match direction {
            Zoom::In => (current + 1).min(INTERFACE_SCALES.len() - 1),
            Zoom::Out => current.saturating_sub(1),
        };
        Self {
            interface_scale: INTERFACE_SCALES[next],
            ..self
        }
    }
}

#[derive(Clone, Copy)]
pub enum Zoom {
    In,
    Out,
}

fn nearest(value: u16, options: &[u16]) -> u16 {
    options
        .iter()
        .copied()
        .min_by_key(|option| option.abs_diff(value))
        .unwrap_or(DEFAULT_SCALE)
}

pub struct Settings {
    path: PathBuf,
    preferences: Preferences,
}

impl Global for Settings {}

impl Settings {
    pub fn load(data_dir: &Path) -> Self {
        let path = data_dir.join(FILE_NAME);
        let preferences = std::fs::read(&path)
            .ok()
            .and_then(|bytes| serde_json::from_slice::<Preferences>(&bytes).ok())
            .unwrap_or_default()
            .within_limits();
        Self { path, preferences }
    }

    pub fn preferences(cx: &App) -> Preferences {
        cx.global::<Self>().preferences
    }

    pub fn scales(cx: &App) -> (f32, f32) {
        let preferences = Self::preferences(cx);
        (
            f32::from(preferences.interface_scale) / 100.,
            f32::from(preferences.text_scale) / 100.,
        )
    }

    pub fn store(preferences: Preferences, cx: &mut App) {
        let settings = cx.global_mut::<Self>();
        settings.preferences = preferences;
        if let Err(error) = settings.save() {
            tracing::warn!(%error, "settings are not saved");
        }
    }

    fn save(&self) -> Result<()> {
        if let Some(directory) = self.path.parent() {
            std::fs::create_dir_all(directory)?;
        }
        std::fs::write(&self.path, serde_json::to_vec_pretty(&self.preferences)?)?;
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn preferences_survive_a_restart() {
        let directory = std::env::temp_dir().join(format!("hopline-{}", std::process::id()));
        let mut settings = Settings::load(&directory);
        settings.preferences = Preferences {
            appearance: Appearance::Dark,
            interface_scale: 125,
            text_scale: 130,
            palette: Palette::Custom,
            custom_hue: 45,
        };
        settings.save().unwrap();
        let restored = Settings::load(&directory).preferences;
        std::fs::remove_dir_all(directory).unwrap();
        assert_eq!(restored, settings.preferences);
    }

    #[test]
    fn unknown_scales_snap_to_an_offered_one() {
        let edited = Preferences {
            interface_scale: 9000,
            text_scale: 0,
            ..Preferences::default()
        };
        let limited = edited.within_limits();
        assert_eq!((limited.interface_scale, limited.text_scale), (150, 85));
    }

    #[test]
    fn zoom_stops_at_the_limits() {
        let largest = Preferences {
            interface_scale: 150,
            ..Preferences::default()
        };
        assert_eq!(largest.zoomed(Zoom::In).interface_scale, 150);
        assert_eq!(largest.zoomed(Zoom::Out).interface_scale, 125);
    }
}
