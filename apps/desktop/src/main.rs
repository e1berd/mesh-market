mod assets;
mod format;
mod motion;
mod palette;
mod scale;
mod session;
mod settings;
mod theme;
mod tray;
mod view;
mod zoom;

use anyhow::Result;
use gpui_kit::component::TitleBar;
use gpui_kit::{
    App, AppContext, AsyncApp, Entity, QuitMode, TaskExt, WindowBounds, WindowOptions, px, size,
};
use tokio::sync::mpsc::UnboundedReceiver;
use tracing_subscriber::EnvFilter;

use crate::session::Session;
use crate::settings::Settings;
use crate::tray::TrayCommand;
use crate::view::Shell;

const DEFAULT_LOG_FILTER: &str =
    "warn,iroh::protocol=error,gpui::text_system=error,zbus::proxy=error";

fn main() -> Result<()> {
    tracing_subscriber::fmt()
        .with_env_filter(
            EnvFilter::try_from_default_env().unwrap_or_else(|_| DEFAULT_LOG_FILTER.into()),
        )
        .with_writer(std::io::stderr)
        .init();

    let config = session::config()?;
    let runtime = tokio::runtime::Runtime::new()?;
    let handle = runtime.handle().clone();

    gpui_kit::application()
        .with_assets(crate::assets::AppAssets)
        .run(move |cx| {
            gpui_kit::init(cx);
            cx.set_global(Settings::load(&config.data_dir));
            theme::install(cx);
            zoom::install(cx);
            view::search::install(cx);

            let session = cx.new(|cx| Session::start(handle, config, cx));
            if let Some(commands) = tray::spawn() {
                let session = session.clone();
                cx.spawn(async move |cx| follow_tray(commands, session, cx).await)
                    .detach();
            }
            open_shell(session, cx);
        });
    Ok(())
}

async fn follow_tray(
    mut commands: UnboundedReceiver<TrayCommand>,
    session: Entity<Session>,
    cx: &mut AsyncApp,
) {
    while let Some(command) = commands.recv().await {
        match command {
            TrayCommand::Available(is_available) => cx.update(|cx| {
                cx.set_quit_mode(if is_available {
                    QuitMode::Explicit
                } else {
                    QuitMode::LastWindowClosed
                });
            }),
            TrayCommand::Open => cx.update(|cx| match cx.windows().first() {
                Some(window) => {
                    let _ = window.update(cx, |_, window, _| window.activate_window());
                }
                None => open_shell(session.clone(), cx),
            }),
            TrayCommand::Quit => {
                let stopped = session.update(cx, |session, cx| session.stop(cx));
                stopped.await;
                cx.update(|cx| cx.quit());
            }
        }
    }
}

fn open_shell(session: Entity<Session>, cx: &mut App) {
    let options = WindowOptions {
        window_bounds: Some(WindowBounds::centered(None, size(px(1040.), px(720.)), cx)),
        window_min_size: Some(size(px(720.), px(520.))),
        app_id: Some("tech.hammerhead.hopline".into()),
        ..TitleBar::window_options()
    };
    gpui_kit::open_window(options, cx, move |window, cx| {
        window.set_window_title("Hopline");
        cx.new(|cx| Shell::new(session, window, cx))
    })
    .detach_and_log_err(cx);
}
