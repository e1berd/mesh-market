use std::sync::Arc;
use std::time::{Duration, Instant};

use gpui_kit::base::{Spring, motion};
use gpui_kit::{App, ElementId, Hsla, SharedString, Window};

const ONE_PIXEL_FRACTION: f32 = 0.1;

pub const SPATIAL_FAST: Spring = material(800., 0.6);
pub const SPATIAL: Spring = material(380., 0.8);
pub const SPATIAL_SLOW: Spring = material(200., 0.8);
pub const EFFECTS: Spring = material(1600., 1.);

pub const fn in_pixels(spring: Spring) -> Spring {
    spring.with_epsilon(ONE_PIXEL_FRACTION)
}

const fn material(stiffness: f64, damping: f32) -> Spring {
    let response_nanos = std::f64::consts::TAU / square_root(stiffness) * 1e9;
    Spring::new(Duration::from_nanos(response_nanos as u64)).with_damping(damping)
}

const fn square_root(value: f64) -> f64 {
    let mut root = value;
    let mut step = 0;
    while step < 24 {
        root = (root + value / root) / 2.;
        step += 1;
    }
    root
}

pub fn follow(
    id: impl Into<ElementId>,
    target: f32,
    spring: Spring,
    window: &mut Window,
    cx: &mut App,
) -> f32 {
    motion::spring(id.into(), target, spring, window, cx)
}

pub fn presence(
    id: impl Into<ElementId>,
    is_present: bool,
    spring: Spring,
    window: &mut Window,
    cx: &mut App,
) -> f32 {
    let id = id.into();
    let mounted = window.use_keyed_state(child(&id, "mounted"), cx, |_, cx| cx.reduce_motion());
    let is_mounted = *mounted.read(cx);
    if !is_mounted {
        mounted.update(cx, |mounted, _| *mounted = true);
        window.request_animation_frame();
    }
    let target = f32::from(u8::from(is_mounted && is_present));
    follow(id, target, spring, window, cx)
}

pub fn seconds(id: &ElementId, is_moving: bool, window: &mut Window, cx: &mut App) -> f32 {
    let started = window.use_keyed_state(child(id, "clock"), cx, |_, _| Instant::now());
    if cx.reduce_motion() {
        return 0.;
    }
    if is_moving {
        window.request_animation_frame();
    }
    started.read(cx).elapsed().as_secs_f32()
}

pub fn child(id: &ElementId, name: &'static str) -> ElementId {
    ElementId::NamedChild(Arc::new(id.clone()), SharedString::new_static(name))
}

pub fn mix(from: Hsla, to: Hsla, amount: f32) -> Hsla {
    from.blend(to.opacity(amount.clamp(0., 1.)))
}

#[cfg(test)]
mod tests {
    use super::square_root;

    #[test]
    fn square_root_converges_for_material_stiffness() {
        for stiffness in [200., 380., 800., 1600., 3800.] {
            assert!((square_root(stiffness) - f64::sqrt(stiffness)).abs() < 1e-9);
        }
    }
}
