use std::cell::Cell;
use std::path::Path;
use std::rc::Rc;

use futures::FutureExt;
use gpui_kit::assets::IconName;
use gpui_kit::{
    AppContext, Bounds, Entity, ExternalPaths, FileDropEvent, Pixels, Point, TestAppContext,
    VisualTestContext, WindowOptions, point, px, size,
};
use hopline_core::{Device, DeviceKind, Snapshot};
use tokio::runtime::Runtime;

use super::Shell;
use super::menu::MenuItem;
use crate::session::Session;
use crate::settings::Settings;

const FIRST_DEVICE: (f32, f32) = (120., 170.);
const SECOND_DEVICE: (f32, f32) = (120., 224.);
const PANE: (f32, f32) = (700., 400.);

fn device(id: &str) -> Device {
    Device {
        id: id.into(),
        name: id.into(),
        kind: DeviceKind::Phone,
        online: true,
        nearby: true,
        trusted: false,
    }
}

fn open<'a>(
    devices: &[&str],
    runtime: &Runtime,
    cx: &'a mut TestAppContext,
) -> (Entity<Shell>, &'a mut VisualTestContext) {
    let snapshot = Snapshot {
        devices: devices.iter().map(|id| device(id)).collect(),
        ..Snapshot::default()
    };
    let handle = runtime.handle().clone();
    let session = cx.update(|cx| {
        gpui_kit::init(cx);
        cx.set_global(Settings::load(Path::new("missing")));
        cx.new(|_| Session::offline(handle, snapshot))
    });
    let opened = cx.update(|cx| {
        gpui_kit::open_window(WindowOptions::default(), cx, |window, cx| {
            cx.new(|cx| Shell::new(session, window, cx))
        })
    });
    cx.run_until_parked();
    let (window, shell) = opened.now_or_never().unwrap().unwrap();
    let cx = VisualTestContext::from_window(window, cx).into_mut();
    cx.simulate_resize(size(px(1040.), px(720.)));
    (shell, cx)
}

fn at((x, y): (f32, f32)) -> Point<Pixels> {
    point(px(x), px(y))
}

fn drag_file_to(position: (f32, f32), cx: &mut VisualTestContext) {
    cx.simulate_event(FileDropEvent::Entered {
        position: at(PANE),
        paths: ExternalPaths(vec!["/tmp/film.mkv".into()].into()),
    });
    cx.simulate_event(FileDropEvent::Pending {
        position: at(position),
    });
    cx.run_until_parked();
}

fn drop_file_at(position: (f32, f32), cx: &mut VisualTestContext) {
    cx.simulate_event(FileDropEvent::Submit {
        position: at(position),
    });
    cx.run_until_parked();
}

#[gpui_kit::test]
fn dropping_on_a_device_row_targets_that_device(cx: &mut TestAppContext) {
    let runtime = Runtime::new().unwrap();
    let (shell, cx) = open(&["phone", "laptop"], &runtime, cx);

    drag_file_to(SECOND_DEVICE, cx);
    shell.read_with(cx, |shell, _| {
        assert!(shell.is_dragging);
        assert_eq!(shell.drop_target.as_deref(), Some("laptop"));
    });

    drop_file_at(SECOND_DEVICE, cx);
    shell.read_with(cx, |shell, _| {
        assert!(!shell.is_dragging);
        assert_eq!(shell.selected.as_deref(), Some("laptop"));
    });
}

#[gpui_kit::test]
fn dropping_on_the_pane_never_guesses_between_devices(cx: &mut TestAppContext) {
    let runtime = Runtime::new().unwrap();
    let (shell, cx) = open(&["phone", "laptop"], &runtime, cx);

    drag_file_to(PANE, cx);
    drop_file_at(PANE, cx);
    shell.read_with(cx, |shell, _| assert_eq!(shell.selected, None));
}

#[gpui_kit::test]
fn dropping_on_the_pane_uses_the_only_device(cx: &mut TestAppContext) {
    let runtime = Runtime::new().unwrap();
    let (shell, cx) = open(&["phone"], &runtime, cx);

    drag_file_to(PANE, cx);
    drop_file_at(PANE, cx);
    shell.read_with(cx, |shell, _| {
        assert_eq!(shell.selected.as_deref(), Some("phone"));
    });
}

#[gpui_kit::test]
fn leaving_the_window_hides_the_drop_target(cx: &mut TestAppContext) {
    let runtime = Runtime::new().unwrap();
    let (shell, cx) = open(&["phone", "laptop"], &runtime, cx);

    drag_file_to(FIRST_DEVICE, cx);
    cx.simulate_event(FileDropEvent::Exited);
    cx.run_until_parked();
    shell.read_with(cx, |shell, _| {
        assert!(!shell.is_dragging);
        assert_eq!(shell.drop_target, None);
    });
}

#[gpui_kit::test]
fn the_device_menu_works_from_the_keyboard(cx: &mut TestAppContext) {
    let runtime = Runtime::new().unwrap();
    let (shell, cx) = open(&["phone"], &runtime, cx);
    let chosen = Rc::new(Cell::new(0));
    let entry = |label: &'static str, value: u8| {
        let chosen = chosen.clone();
        MenuItem {
            icon: IconName::Trash,
            label: label.into(),
            is_checked: false,
            is_destructive: false,
            action: Rc::new(move |_, _, _| chosen.set(value)),
        }
    };
    let entries = vec![entry("first", 1), entry("second", 2)];

    shell.update_in(cx, |shell, window, cx| {
        shell.open_menu(entries, Bounds::default(), window, cx);
    });
    cx.run_until_parked();
    cx.simulate_keystrokes("down down enter");

    assert_eq!(chosen.get(), 2);
    shell.read_with(cx, |shell, _| assert!(!shell.menu.is_open()));
}

#[gpui_kit::test]
fn escape_closes_the_menu_without_choosing(cx: &mut TestAppContext) {
    let runtime = Runtime::new().unwrap();
    let (shell, cx) = open(&["phone"], &runtime, cx);

    shell.update_in(cx, |shell, window, cx| {
        shell.open_menu(Vec::new(), Bounds::default(), window, cx);
    });
    cx.run_until_parked();
    cx.simulate_keystrokes("escape");
    shell.read_with(cx, |shell, _| assert!(!shell.menu.is_open()));
}
