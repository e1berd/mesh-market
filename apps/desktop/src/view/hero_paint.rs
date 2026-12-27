use std::f32::consts::{FRAC_PI_2, TAU};

use gpui_kit::{Bounds, Hsla, PathBuilder, Pixels, Point, Window, fill, point, px, size};

const DESIGN_SIDE: f32 = 300.;
const RING_RADIUS: f32 = 131.;
const RING_STROKE: f32 = 11.;
const RING_WAVES: f32 = 16.;
const RING_AMPLITUDE: f32 = 5.;
const RING_GAP: f32 = 0.13;
const FLAT_ENDS: f32 = 0.06;
const RESTING_RADIUS: f32 = 98.;
const GROWTH: f32 = 36.;
const FINAL_ROTATION: f32 = 0.39;
const MARK_STROKE: f32 = 19.;
const OUTLINE_POINTS: usize = 240;
const CHECK: [(f32, f32); 3] = [(-46., 4.), (-15., 35.), (47., -31.)];
const CROSS: [[(f32, f32); 2]; 2] = [[(-34., -34.), (34., 34.)], [(34., -34.), (-34., 34.)]];

#[derive(Clone, Copy)]
pub struct HeroColors {
    pub rest: Hsla,
    pub accent: Hsla,
    pub on_accent: Hsla,
    pub track: Hsla,
}

#[derive(Clone, Copy)]
pub struct HeroPose {
    pub progress: f32,
    pub spin: f32,
    pub wave: f32,
    pub grown: f32,
    pub tint: f32,
    pub failed: f32,
    pub mark: f32,
}

struct Brush<'a> {
    center: Point<Pixels>,
    unit: f32,
    window: &'a mut Window,
}

impl HeroPose {
    pub fn paint(self, bounds: Bounds<Pixels>, colors: HeroColors, window: &mut Window) {
        let mut brush = Brush {
            center: bounds.center(),
            unit: f32::from(bounds.size.width) / DESIGN_SIDE,
            window,
        };
        self.paint_shape(&mut brush, colors);
        self.paint_ring(&mut brush, colors);
        self.paint_mark(&mut brush, colors.on_accent.opacity(self.tint));
    }

    fn paint_shape(self, brush: &mut Brush, colors: HeroColors) {
        let radius = RESTING_RADIUS + GROWTH * self.grown;
        let cookie = 0.04 * (1. - self.grown);
        let sunny = 0.075 * self.grown * (1. - self.failed);
        let outline: Vec<_> = (0..OUTLINE_POINTS)
            .map(|step| {
                let angle = TAU * step as f32 / OUTLINE_POINTS as f32;
                let ripple = cookie * (12. * angle).cos() + sunny * (8. * angle).cos();
                polar(radius * (1. + ripple), angle + FINAL_ROTATION * self.grown)
            })
            .collect();
        brush.fill(
            &outline,
            colors.rest.blend(colors.accent.opacity(self.tint)),
        );
    }

    fn paint_ring(self, brush: &mut Brush, colors: HeroColors) {
        let opacity = (1. - self.tint * 2.).max(0.);
        if opacity == 0. {
            return;
        }
        let end = self.progress * TAU;
        let calm = (self.progress.min(1. - self.progress) / FLAT_ENDS).clamp(0., 1.);
        let track = (end + RING_GAP).min(TAU)..(TAU - RING_GAP);
        if track.start < track.end {
            let points = arc(track.start, track.end, |angle| {
                polar(RING_RADIUS, angle + self.spin)
            });
            brush.stroke(&points, RING_STROKE, colors.track.opacity(opacity));
        }
        let points = arc(0., end.max(0.01), |angle| {
            let ripple = (angle * RING_WAVES - self.wave).sin();
            let radius = RING_RADIUS + RING_AMPLITUDE * calm * ripple;
            polar(radius, angle + self.spin)
        });
        brush.stroke(&points, RING_STROKE, colors.accent.opacity(opacity));
    }

    fn paint_mark(self, brush: &mut Brush, color: Hsla) {
        if self.mark <= 0. || self.tint <= 0. {
            return;
        }
        if self.failed > 0.5 {
            for line in CROSS {
                brush.stroke(&drawn_part(&line, self.mark), MARK_STROKE, color);
            }
        } else {
            let drawn = drawn_part(&CHECK, self.mark);
            brush.stroke(&drawn, MARK_STROKE, color);
            if drawn.len() == CHECK.len() {
                brush.dot(CHECK[1], MARK_STROKE, color);
            }
        }
    }
}

impl Brush<'_> {
    fn place(&self, (x, y): (f32, f32)) -> Point<Pixels> {
        self.center + point(px(x * self.unit), px(y * self.unit))
    }

    fn fill(&mut self, outline: &[(f32, f32)], color: Hsla) {
        let mut path = PathBuilder::fill();
        self.trace(&mut path, outline);
        path.close();
        if let Ok(path) = path.build() {
            self.window.paint_path(path, color);
        }
    }

    fn stroke(&mut self, points: &[(f32, f32)], width: f32, color: Hsla) {
        let mut path = PathBuilder::stroke(px(width * self.unit));
        self.trace(&mut path, points);
        if let Ok(path) = path.build() {
            self.window.paint_path(path, color);
        }
        for end in [points.first(), points.last()].into_iter().flatten() {
            self.dot(*end, width, color);
        }
    }

    fn dot(&mut self, center: (f32, f32), diameter: f32, color: Hsla) {
        let diameter = px(diameter * self.unit);
        let origin = self.place(center) - point(diameter / 2., diameter / 2.);
        let circle = Bounds::new(origin, size(diameter, diameter));
        self.window
            .paint_quad(fill(circle, color).corner_radii(diameter / 2.));
    }

    fn trace(&self, path: &mut PathBuilder, points: &[(f32, f32)]) {
        for (index, vertex) in points.iter().enumerate() {
            if index == 0 {
                path.move_to(self.place(*vertex));
            } else {
                path.line_to(self.place(*vertex));
            }
        }
    }
}

fn polar(radius: f32, angle: f32) -> (f32, f32) {
    let (sine, cosine) = (angle - FRAC_PI_2).sin_cos();
    (radius * cosine, radius * sine)
}

fn arc(from: f32, to: f32, vertex: impl Fn(f32) -> (f32, f32)) -> Vec<(f32, f32)> {
    let steps = ((to - from) / TAU * OUTLINE_POINTS as f32).ceil().max(1.) as usize;
    (0..=steps)
        .map(|step| vertex(from + (to - from) * step as f32 / steps as f32))
        .collect()
}

fn drawn_part(line: &[(f32, f32)], amount: f32) -> Vec<(f32, f32)> {
    let length = |pair: &[(f32, f32)]| (pair[1].0 - pair[0].0).hypot(pair[1].1 - pair[0].1);
    let mut left = line.windows(2).map(length).sum::<f32>() * amount;
    let mut drawn = vec![line[0]];
    for pair in line.windows(2) {
        let share = (left / length(pair)).clamp(0., 1.);
        if share > 0. {
            let (from, to) = (pair[0], pair[1]);
            let reached = |from: f32, to: f32| from + (to - from) * share;
            drawn.push((reached(from.0, to.0), reached(from.1, to.1)));
        }
        left -= length(pair);
    }
    drawn
}

#[cfg(test)]
mod tests {
    use super::{CHECK, drawn_part};

    #[test]
    fn the_check_mark_grows_to_its_full_length() {
        assert_eq!(drawn_part(&CHECK, 0.), [CHECK[0]]);
        assert_eq!(drawn_part(&CHECK, 0.2).len(), 2);
        assert_eq!(drawn_part(&CHECK, 1.).len(), 3);
    }
}
