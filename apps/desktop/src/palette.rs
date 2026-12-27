use std::sync::LazyLock;

use gpui_kit::{Hsla, Rgba, rgb};
use material_colors::hct::Hct;
use serde::{Deserialize, Serialize};
use serde_json::{Map, Value};

const BUNDLED: &str = include_str!("../themes/hopline.json");
const NEUTRAL_CHROMA_LIMIT: f64 = 12.;
const CUSTOM_CHROMA: f64 = 52.;
const CUSTOM_ACCENT_CHROMA: f64 = 44.;
const ERROR: Hue = Hue(25., 84.);
pub const HUE_STEP: u16 = 15;
pub const DEFAULT_HUE: u16 = 210;

static OCEAN: LazyLock<Value> =
    LazyLock::new(|| serde_json::from_str(BUNDLED).expect("the bundled theme is valid"));

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum Palette {
    #[default]
    Ocean,
    Indigo,
    Violet,
    Rose,
    Coral,
    Amber,
    Emerald,
    Teal,
    Graphite,
    Custom,
}

pub const CHOICES: [(Palette, &str); 10] = [
    (Palette::Ocean, "Океан"),
    (Palette::Indigo, "Индиго"),
    (Palette::Violet, "Фиалка"),
    (Palette::Rose, "Роза"),
    (Palette::Coral, "Коралл"),
    (Palette::Amber, "Янтарь"),
    (Palette::Emerald, "Изумруд"),
    (Palette::Teal, "Бирюза"),
    (Palette::Graphite, "Графит"),
    (Palette::Custom, "Свой цвет"),
];

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Scheme {
    pub palette: Palette,
    pub hue: u16,
}

#[derive(Clone, Copy)]
struct Hue(f64, f64);

#[derive(Clone, Copy)]
enum Source {
    Primary,
    Secondary,
    Tertiary,
    Neutral,
    Variant,
    Error,
}

struct Role {
    name: &'static str,
    source: Source,
    light: u8,
    dark: u8,
}

const fn role(name: &'static str, source: Source, light: u8, dark: u8) -> Role {
    Role {
        name,
        source,
        light,
        dark,
    }
}

const ROLES: [Role; 30] = [
    role("background", Source::Neutral, 99, 10),
    role("foreground", Source::Neutral, 10, 92),
    role("border", Source::Variant, 88, 22),
    role("input.border", Source::Variant, 32, 78),
    role("ring", Source::Tertiary, 42, 80),
    role("accent.background", Source::Primary, 88, 32),
    role("accent.foreground", Source::Primary, 10, 92),
    role("danger.background", Source::Error, 40, 80),
    role("danger.foreground", Source::Error, 100, 20),
    role("muted.background", Source::Neutral, 95, 17),
    role("muted.foreground", Source::Variant, 32, 78),
    role("primary.background", Source::Primary, 40, 80),
    role("primary.foreground", Source::Primary, 100, 20),
    role("secondary.background", Source::Secondary, 89, 28),
    role("secondary.foreground", Source::Secondary, 12, 90),
    role("info.background", Source::Tertiary, 42, 80),
    role("info.foreground", Source::Tertiary, 100, 20),
    role("group_box.background", Source::Tertiary, 89, 32),
    role("group_box.foreground", Source::Tertiary, 12, 92),
    role("list.hover.background", Source::Neutral, 90, 25),
    role("sidebar.background", Source::Neutral, 94, 4),
    role("sidebar.border", Source::Neutral, 94, 4),
    role("title_bar.background", Source::Neutral, 94, 4),
    role("title_bar.border", Source::Neutral, 94, 4),
    role("popover.background", Source::Neutral, 95, 17),
    role("popover.foreground", Source::Neutral, 10, 92),
    role("button.info.background", Source::Tertiary, 42, 80),
    role("button.info.foreground", Source::Tertiary, 100, 20),
    role("button.info.hover.background", Source::Tertiary, 36, 85),
    role("button.info.active.background", Source::Tertiary, 30, 75),
];

impl Scheme {
    pub fn theme_set(self) -> Value {
        let mut set = OCEAN.clone();
        let Some((primary, tertiary)) = self.hues() else {
            return set;
        };
        for theme in set["themes"].as_array_mut().into_iter().flatten() {
            let is_dark = theme["mode"] == "dark";
            let colors: Map<_, _> = ROLES
                .iter()
                .map(|role| {
                    let color = role.color(primary, tertiary, is_dark);
                    (role.name.to_owned(), format!("#{color:06X}").into())
                })
                .collect();
            theme["colors"] = Value::Object(colors);
        }
        set
    }

    pub fn color(self, name: &str, is_dark: bool) -> Hsla {
        match self.hues() {
            Some((primary, tertiary)) => ROLES
                .iter()
                .find(|role| role.name == name)
                .map(|role| rgb(role.color(primary, tertiary, is_dark)).into())
                .unwrap_or_default(),
            None => bundled_color(name, is_dark).unwrap_or_default(),
        }
    }

    fn hues(self) -> Option<(Hue, Hue)> {
        Some(match self.palette {
            Palette::Ocean => return None,
            Palette::Indigo => (Hue(272., 56.), Hue(345., 48.)),
            Palette::Violet => (Hue(296., 54.), Hue(165., 38.)),
            Palette::Rose => (Hue(2., 60.), Hue(292., 46.)),
            Palette::Coral => (Hue(36., 62.), Hue(200., 34.)),
            Palette::Amber => (Hue(76., 52.), Hue(155., 38.)),
            Palette::Emerald => (Hue(150., 44.), Hue(232., 44.)),
            Palette::Teal => (Hue(195., 38.), Hue(300., 44.)),
            Palette::Graphite => (Hue(245., 8.), Hue(255., 50.)),
            Palette::Custom => {
                let hue = f64::from(self.hue % 360);
                (
                    Hue(hue, CUSTOM_CHROMA),
                    Hue(accent_hue(hue), CUSTOM_ACCENT_CHROMA),
                )
            }
        })
    }
}

impl Role {
    fn color(&self, primary: Hue, tertiary: Hue, is_dark: bool) -> u32 {
        let is_neutral = primary.1 < NEUTRAL_CHROMA_LIMIT;
        let tinted = |usual, neutral| Hue(primary.0, if is_neutral { neutral } else { usual });
        let Hue(hue, chroma) = match self.source {
            Source::Primary => primary,
            Source::Tertiary => tertiary,
            Source::Secondary => tinted(18., 5.),
            Source::Neutral => tinted(6., 2.),
            Source::Variant => tinted(9., 4.),
            Source::Error => ERROR,
        };
        let tone = if is_dark { self.dark } else { self.light };
        tone_color(hue, chroma, tone)
    }
}

pub fn hue_color(hue: u16, is_dark: bool) -> Hsla {
    rgb(tone_color(
        f64::from(hue),
        CUSTOM_CHROMA,
        if is_dark { 75 } else { 55 },
    ))
    .into()
}

fn tone_color(hue: f64, chroma: f64, tone: u8) -> u32 {
    let color = material_colors::color::Rgb::from(Hct::from(hue, chroma, f64::from(tone)));
    color.as_u32() & 0x00FF_FFFF
}

fn accent_hue(hue: f64) -> f64 {
    const MUDDY: std::ops::RangeInclusive<f64> = 5.0..=115.;
    let shifted = (hue + 60.) % 360.;
    if MUDDY.contains(&shifted) {
        (hue + 270.) % 360.
    } else {
        shifted
    }
}

fn bundled_color(name: &str, is_dark: bool) -> Option<Hsla> {
    let mode = if is_dark { "dark" } else { "light" };
    let mut themes = OCEAN["themes"].as_array()?.iter();
    let theme = themes.find(|theme| theme["mode"] == mode)?;
    let color = theme["colors"][name].as_str()?;
    Rgba::try_from(color).ok().map(Hsla::from)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn every_palette_fills_the_same_roles_as_the_bundled_theme() {
        for theme in OCEAN["themes"].as_array().unwrap() {
            let bundled = theme["colors"].as_object().unwrap();
            let mut names: Vec<_> = ROLES.iter().map(|role| role.name).collect();
            names.sort_unstable();
            let mut expected: Vec<_> = bundled.keys().map(String::as_str).collect();
            expected.sort_unstable();
            assert_eq!(names, expected);
        }
    }

    #[test]
    fn text_stays_readable_in_every_palette() {
        let hues = (0..360).step_by(usize::from(HUE_STEP));
        let custom = hues.map(|hue| (Palette::Custom, u16::try_from(hue).unwrap()));
        let fixed = CHOICES.map(|(palette, _)| (palette, DEFAULT_HUE));
        for (palette, hue) in custom.chain(fixed) {
            let scheme = Scheme { palette, hue };
            for is_dark in [false, true] {
                for name in ["primary", "accent", "secondary", "info", "group_box"] {
                    let color = |part| scheme.color(&format!("{name}.{part}"), is_dark);
                    let ratio = contrast(color("background"), color("foreground"));
                    assert!(ratio >= 4.5, "{palette:?} {hue} {name}: {ratio}");
                }
            }
        }
    }

    fn contrast(first: Hsla, second: Hsla) -> f32 {
        let luminance = |color: Hsla| {
            let linear = |part: f32| {
                if part <= 0.04045 {
                    part / 12.92
                } else {
                    ((part + 0.055) / 1.055).powf(2.4)
                }
            };
            let color = Rgba::from(color);
            0.2126 * linear(color.r) + 0.7152 * linear(color.g) + 0.0722 * linear(color.b)
        };
        let (first, second) = (luminance(first), luminance(second));
        (first.max(second) + 0.05) / (first.min(second) + 0.05)
    }
}
