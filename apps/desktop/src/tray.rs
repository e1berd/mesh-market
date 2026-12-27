use tokio::sync::mpsc::UnboundedReceiver;

#[derive(Debug, Clone, Copy)]
pub enum TrayCommand {
    Available(bool),
    Open,
    Quit,
}

#[cfg(target_os = "linux")]
pub fn spawn() -> Option<UnboundedReceiver<TrayCommand>> {
    linux::spawn()
}

#[cfg(not(target_os = "linux"))]
pub fn spawn() -> Option<UnboundedReceiver<TrayCommand>> {
    None
}

#[cfg(target_os = "linux")]
mod linux {
    use ksni::blocking::TrayMethods;
    use ksni::menu::StandardItem;
    use ksni::{MenuItem, Tray};
    use tokio::sync::mpsc::{UnboundedReceiver, UnboundedSender, unbounded_channel};

    use super::TrayCommand;

    struct HoplineTray {
        commands: UnboundedSender<TrayCommand>,
    }

    impl HoplineTray {
        fn item(label: &str, command: TrayCommand) -> MenuItem<Self> {
            StandardItem {
                label: label.into(),
                activate: Box::new(move |tray: &mut Self, _| tray.send(command)),
                ..Default::default()
            }
            .into()
        }

        fn send(&self, command: TrayCommand) {
            let _ = self.commands.send(command);
        }
    }

    impl Tray for HoplineTray {
        fn id(&self) -> String {
            "hopline".into()
        }

        fn title(&self) -> String {
            "Hopline".into()
        }

        fn icon_name(&self) -> String {
            "network-transmit-receive".into()
        }

        fn activate(&mut self, _x: i32, _y: i32, _token: Option<String>) {
            self.send(TrayCommand::Open);
        }

        fn tray_available(&self) {
            self.send(TrayCommand::Available(true));
        }

        fn tray_unavailable(&self, _reason: ksni::Error) -> bool {
            self.send(TrayCommand::Available(false));
            true
        }

        fn menu(&self) -> Vec<MenuItem<Self>> {
            vec![
                Self::item("Открыть Hopline", TrayCommand::Open),
                MenuItem::Separator,
                Self::item("Выйти", TrayCommand::Quit),
            ]
        }
    }

    pub fn spawn() -> Option<UnboundedReceiver<TrayCommand>> {
        let (commands, receiver) = unbounded_channel();
        let tray = || HoplineTray {
            commands: commands.clone(),
        };
        let spawned = tray()
            .spawn()
            .inspect(|_| tray().send(TrayCommand::Available(true)))
            .or_else(|_| tray().assume_sni_available(true).spawn());
        match spawned {
            Ok(handle) => {
                std::mem::forget(handle);
                Some(receiver)
            }
            Err(error) => {
                tracing::warn!(%error, "the system tray is unavailable");
                None
            }
        }
    }
}
