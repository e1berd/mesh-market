use gpui_kit::{Bounds, Corners, Hsla, Pixels, Window, fill, point, px, size};
use qrcode::{Color, EcLevel, QrCode};

const EYE_SIDE: usize = 7;
const EYE_RADIUS: f32 = 2.2;
const DOT_RADIUS: f32 = 0.5;

pub struct QrPattern {
    side: usize,
    modules: Vec<Color>,
}

impl QrPattern {
    pub fn new(text: &str) -> Option<Self> {
        let code = QrCode::with_error_correction_level(text, EcLevel::L).ok()?;
        Some(Self {
            side: code.width(),
            modules: code.to_colors(),
        })
    }

    pub fn paint(&self, bounds: Bounds<Pixels>, ink: Hsla, paper: Hsla, window: &mut Window) {
        let unit = bounds.size.width / self.side as f32;
        for row in 0..self.side {
            for column in 0..self.side {
                if self.is_dot(row, column) {
                    let radii = self.dot_corners(row, column).map(|is_round| {
                        if *is_round { unit * DOT_RADIUS } else { px(0.) }
                    });
                    let dot = cells(bounds, unit, row, column, 1, window);
                    window.paint_quad(fill(dot, ink).corner_radii(radii));
                }
            }
        }
        let far = self.side - EYE_SIDE;
        for (row, column) in [(0, 0), (0, far), (far, 0)] {
            for (inset, color) in [(0, ink), (1, paper), (2, ink)] {
                let count = EYE_SIDE - 2 * inset;
                let layer = cells(bounds, unit, row + inset, column + inset, count, window);
                let radius = unit * EYE_RADIUS * count as f32 / EYE_SIDE as f32;
                window.paint_quad(fill(layer, color).corner_radii(radius));
            }
        }
    }

    fn is_dot(&self, row: usize, column: usize) -> bool {
        let far = self.side - EYE_SIDE;
        let is_eye = (row < EYE_SIDE && (column < EYE_SIDE || column >= far))
            || (row >= far && column < EYE_SIDE);
        !is_eye && self.modules[row * self.side + column] == Color::Dark
    }

    fn dot_corners(&self, row: usize, column: usize) -> Corners<bool> {
        let above = row > 0 && self.is_dot(row - 1, column);
        let below = row + 1 < self.side && self.is_dot(row + 1, column);
        let before = column > 0 && self.is_dot(row, column - 1);
        let after = column + 1 < self.side && self.is_dot(row, column + 1);
        Corners {
            top_left: !above && !before,
            top_right: !above && !after,
            bottom_right: !below && !after,
            bottom_left: !below && !before,
        }
    }
}

fn cells(
    bounds: Bounds<Pixels>,
    unit: Pixels,
    row: usize,
    column: usize,
    count: usize,
    window: &Window,
) -> Bounds<Pixels> {
    let scale = window.scale_factor();
    let snapped = |edge: Pixels| px((f32::from(edge) * scale).round() / scale);
    let edges = |origin: Pixels, index: usize| {
        let from = snapped(origin + unit * index as f32);
        let to = snapped(origin + unit * (index + count) as f32);
        (from, to - from)
    };
    let (left, width) = edges(bounds.origin.x, column);
    let (top, height) = edges(bounds.origin.y, row);
    Bounds::new(point(left, top), size(width, height))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn neighbouring_dots_merge_and_ends_stay_round() {
        let mut modules = vec![Color::Light; 21 * 21];
        modules[10 * 21 + 10] = Color::Dark;
        modules[10 * 21 + 11] = Color::Dark;
        let pattern = QrPattern { side: 21, modules };
        let first = pattern.dot_corners(10, 10);
        assert!(first.top_left && first.bottom_left);
        assert!(!first.top_right && !first.bottom_right);
    }
}
