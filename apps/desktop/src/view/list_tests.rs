use gpui_kit::{Entity, Modifiers, TestAppContext, VisualTestContext};
use hopline_core::{Broadcast, Transfer, TransferDirection};
use tokio::runtime::Runtime;

use super::tests::{FIRST_ROW, PANE, at, drag_file_to, drop_file_at, open, transfer};
use super::{Page, Shell};
use crate::palette::Palette;
use crate::settings::Settings;
use crate::theme;

const BROADCAST_NAV: (f32, f32) = (120., 114.);
const INCOMING_TAB: (f32, f32) = (480., 148.);

fn receive(shell: &Entity<Shell>, cx: &mut VisualTestContext) {
    let received = Transfer {
        direction: TransferDirection::Incoming,
        ..transfer("scan", &["scan.pdf"])
    };
    let session = shell.read_with(cx, |shell, _| shell.session.clone());
    session.update(cx, |session, cx| {
        session.snapshot.transfers.push(received);
        cx.notify();
    });
    cx.run_until_parked();
}

fn broadcast(shell: &Entity<Shell>, cx: &mut VisualTestContext) {
    let session = shell.read_with(cx, |shell, _| shell.session.clone());
    session.update(cx, |session, cx| {
        session.snapshot.broadcast = Some(Broadcast {
            code: Some("blobacdx7kexample".into()),
            file_names: vec!["film.mkv".into()],
            total_bytes: 10,
            downloads: 3,
            active: 1,
        });
        cx.notify();
    });
    cx.run_until_parked();
}

#[gpui_kit::test]
fn received_files_live_under_their_own_tab(cx: &mut TestAppContext) {
    let runtime = Runtime::new().unwrap();
    let (shell, cx) = open(&["phone"], &runtime, cx);
    receive(&shell, cx);

    cx.simulate_click(at(INCOMING_TAB), Modifiers::default());
    cx.run_until_parked();
    cx.simulate_click(at(FIRST_ROW), Modifiers::default());
    cx.run_until_parked();
    shell.read_with(cx, |shell, _| {
        assert_eq!(shell.tab, TransferDirection::Incoming);
        assert_eq!(shell.opened_transfer.as_deref(), Some("scan"));
    });
}

#[gpui_kit::test]
fn a_running_broadcast_is_the_first_sent_row(cx: &mut TestAppContext) {
    let runtime = Runtime::new().unwrap();
    let (shell, cx) = open(&["phone"], &runtime, cx);
    broadcast(&shell, cx);

    cx.simulate_click(at(FIRST_ROW), Modifiers::default());
    cx.run_until_parked();
    shell.read_with(cx, |shell, _| {
        assert_eq!(shell.page, Page::Broadcast);
        assert_eq!(shell.opened_transfer, None);
    });
}

#[gpui_kit::test]
fn files_dropped_on_the_broadcast_page_go_to_no_device(cx: &mut TestAppContext) {
    let runtime = Runtime::new().unwrap();
    let (shell, cx) = open(&["phone"], &runtime, cx);
    cx.simulate_click(at(BROADCAST_NAV), Modifiers::default());
    cx.run_until_parked();

    drag_file_to(PANE, cx);
    drop_file_at(PANE, cx);
    shell.read_with(cx, |shell, _| {
        assert_eq!(shell.page, Page::Broadcast);
        assert_eq!(shell.selected, None);
    });
}

#[gpui_kit::test]
fn a_chosen_palette_recolours_the_theme(cx: &mut TestAppContext) {
    use gpui_kit::component::ActiveTheme;
    let directory = std::env::temp_dir().join(format!("hopline-palette-{}", std::process::id()));
    cx.update(|cx| {
        gpui_kit::init(cx);
        cx.set_global(Settings::load(&directory));
        theme::install(cx);
        let before = cx.theme().primary;
        let changed = crate::settings::Preferences {
            palette: Palette::Emerald,
            ..Settings::preferences(cx)
        };
        theme::change(changed, None, cx);
        assert_ne!(cx.theme().primary, before);
    });
    std::fs::remove_dir_all(directory).unwrap();
}
