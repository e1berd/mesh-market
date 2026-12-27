use std::cell::Cell;
use std::path::Path;
use std::rc::Rc;

use futures::FutureExt;
use gpui_kit::assets::IconName;
use gpui_kit::{
    AppContext, Bounds, Entity, ExternalPaths, FileDropEvent, Focusable, Modifiers, Pixels, Point,
    TestAppContext, VisualTestContext, WindowOptions, point, px, size,
};
use hopline_core::{Device, DeviceKind, Snapshot, Transfer, TransferDirection, TransferState};
use tokio::runtime::Runtime;

use super::Shell;
use super::menu::MenuItem;
use super::search;
use crate::session::Session;
use crate::settings::Settings;

const FIRST_DEVICE: (f32, f32) = (120., 212.);
const SECOND_DEVICE: (f32, f32) = (120., 266.);
pub(super) const FIRST_ROW: (f32, f32) = (400., 226.);
const FIRST_ROW_ACTION: (f32, f32) = (1000., 226.);
const THIS_DEVICE: (f32, f32) = (100., 650.);
pub(super) const PANE: (f32, f32) = (700., 400.);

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

pub(super) fn transfer(id: &str, files: &[&str]) -> Transfer {
    Transfer {
        id: id.into(),
        direction: TransferDirection::Outgoing,
        state: TransferState::Transferring,
        peer_id: Some("phone".into()),
        peer: "phone".into(),
        is_by_code: false,
        is_text: false,
        text: None,
        file_names: files.iter().map(|&name| name.into()).collect(),
        total_bytes: 100,
        done_bytes: 40,
        bytes_per_second: None,
        took_ms: None,
        updated_at_ms: 0,
        saved_paths: Vec::new(),
        error: None,
    }
}

pub(super) fn open<'a>(
    devices: &[&str],
    runtime: &Runtime,
    cx: &'a mut TestAppContext,
) -> (Entity<Shell>, &'a mut VisualTestContext) {
    let snapshot = Snapshot {
        devices: devices.iter().map(|id| device(id)).collect(),
        transfers: vec![transfer("album", &["beach.jpg", "sunset.jpg"])],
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

pub(super) fn at((x, y): (f32, f32)) -> Point<Pixels> {
    point(px(x), px(y))
}

pub(super) fn drag_file_to(position: (f32, f32), cx: &mut VisualTestContext) {
    cx.simulate_event(FileDropEvent::Entered {
        position: at(PANE),
        paths: ExternalPaths(vec!["/tmp/film.mkv".into()].into()),
    });
    cx.simulate_event(FileDropEvent::Pending {
        position: at(position),
    });
    cx.run_until_parked();
}

pub(super) fn drop_file_at(position: (f32, f32), cx: &mut VisualTestContext) {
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

#[gpui_kit::test]
fn a_click_opens_the_transfer_and_escape_returns(cx: &mut TestAppContext) {
    let runtime = Runtime::new().unwrap();
    let (shell, cx) = open(&["phone"], &runtime, cx);

    cx.simulate_click(at(FIRST_ROW), Modifiers::default());
    cx.run_until_parked();
    shell.read_with(cx, |shell, _| {
        assert_eq!(shell.opened_transfer.as_deref(), Some("album"));
    });

    cx.simulate_keystrokes("escape");
    shell.read_with(cx, |shell, _| assert_eq!(shell.opened_transfer, None));
}

#[gpui_kit::test]
fn the_row_button_does_not_open_the_transfer(cx: &mut TestAppContext) {
    let runtime = Runtime::new().unwrap();
    let (shell, cx) = open(&["phone"], &runtime, cx);

    cx.simulate_click(at(FIRST_ROW_ACTION), Modifiers::default());
    cx.run_until_parked();
    shell.read_with(cx, |shell, _| assert_eq!(shell.opened_transfer, None));
}

#[gpui_kit::test]
fn the_shortcut_moves_focus_to_the_file_search(cx: &mut TestAppContext) {
    let runtime = Runtime::new().unwrap();
    let (shell, cx) = open(&["phone"], &runtime, cx);
    cx.update(|window, cx| {
        search::install(cx);
        let focus = shell.read(cx).page_focus.clone();
        shell.update(cx, |shell, cx| {
            shell.open_transfer("album".into(), window, cx)
        });
        assert!(focus.is_focused(window));
    });
    cx.run_until_parked();

    cx.simulate_keystrokes("ctrl-f");
    cx.update(|window, cx| {
        let shell = shell.read(cx);
        assert_eq!(shell.opened_transfer, None);
        assert!(shell.search.focus_handle(cx).is_focused(window));
    });
}

#[test]
fn search_looks_inside_a_transfer_and_shows_the_match() {
    let album = transfer("album", &["beach.jpg", "Sunset.jpg"]);
    assert!(search::matches(&album, "sunset"));
    assert!(!search::matches(&album, "phone"));
    assert_eq!(search::title(&album, "sunset"), "Sunset.jpg и ещё 1 файл");
}

#[test]
fn a_text_is_listed_and_found_by_its_content() {
    let note = Transfer {
        is_text: true,
        text: Some("Код от двери\n4815".into()),
        ..transfer("note", &["message.txt"])
    };
    assert_eq!(search::title(&note, ""), "Код от двери");
    assert!(search::matches(&note, "4815"));
    assert!(!search::matches(&note, "message"));
}

#[gpui_kit::test]
fn escape_leaves_the_name_of_this_device_alone(cx: &mut TestAppContext) {
    let runtime = Runtime::new().unwrap();
    let (shell, cx) = open(&["phone"], &runtime, cx);
    let is_renaming =
        |cx: &mut gpui_kit::VisualTestContext| shell.read_with(cx, |shell, _| shell.is_renaming);

    cx.simulate_click(at(THIS_DEVICE), Modifiers::default());
    cx.run_until_parked();
    assert!(is_renaming(cx));
    cx.simulate_keystrokes("escape");
    assert!(!is_renaming(cx));
}

#[gpui_kit::test]
fn a_click_elsewhere_saves_and_closes_the_name_field(cx: &mut TestAppContext) {
    let runtime = Runtime::new().unwrap();
    let (shell, cx) = open(&["phone"], &runtime, cx);

    cx.simulate_click(at(THIS_DEVICE), Modifiers::default());
    cx.run_until_parked();
    cx.simulate_click(at(PANE), Modifiers::default());
    cx.run_until_parked();
    assert!(!shell.read_with(cx, |shell, _| shell.is_renaming));
}
