use std::path::{Path, PathBuf};
use std::time::Duration;

use hopline_core::{Hopline, NodeConfig, Snapshot, Transfer, TransferDirection, TransferState};
use tempfile::TempDir;

const DEADLINE: Duration = Duration::from_secs(60);

struct Peer {
    node: Hopline,
    home: TempDir,
}

impl Peer {
    async fn start(name: &str) -> Self {
        engine::isolate_lan_discovery_for_tests();
        engine::storage::TEMP_DIR.get_or_init(blob_stores_shared_by_all_peers);
        let home = tempfile::tempdir().unwrap();
        let node = Hopline::start(NodeConfig {
            data_dir: home.path().join("data"),
            receive_dir: home.path().join("received"),
            default_name: Some(name.to_owned()),
        })
        .await
        .unwrap();
        Self { node, home }
    }

    async fn wait_for<T>(&self, what: &str, find: impl Fn(&Snapshot) -> Option<T>) -> T {
        let mut snapshots = self.node.subscribe();
        tokio::time::timeout(DEADLINE, async {
            loop {
                if let Some(found) = find(&snapshots.borrow_and_update()) {
                    return found;
                }
                snapshots.changed().await.unwrap();
            }
        })
        .await
        .unwrap_or_else(|_| {
            let snapshot = self.node.snapshot();
            panic!("timed out waiting for {what}: {snapshot:#?}")
        })
    }
}

fn blob_stores_shared_by_all_peers() -> PathBuf {
    let root = Path::new(env!("CARGO_TARGET_TMPDIR")).join("blob-stores");
    std::fs::create_dir_all(&root).unwrap();
    root
}

async fn paired_peers() -> (Peer, Peer) {
    let laptop = Peer::start("Laptop").await;
    let phone = Peer::start("Phone").await;
    let code = laptop.node.open_pairing().await.unwrap();
    let mut attempts = 0;
    while let Err(error) = phone.node.join(&code).await {
        attempts += 1;
        assert!(attempts < 10, "pairing failed: {error:#}");
        tokio::time::sleep(Duration::from_secs(2)).await;
    }
    (laptop, phone)
}

fn write_files(root: &Path) -> Vec<PathBuf> {
    let album = root.join("album");
    std::fs::create_dir_all(album.join("nested")).unwrap();
    std::fs::write(album.join("nested/cover.bin"), vec![7u8; 3_000_000]).unwrap();
    let note = root.join("заметка.txt");
    std::fs::write(&note, "привет").unwrap();
    vec![album, note]
}

#[tokio::test(flavor = "multi_thread")]
async fn sends_a_folder_and_a_file_after_the_receiver_accepts() {
    let (laptop, phone) = paired_peers().await;
    let phone_id = laptop
        .wait_for("the phone to be paired", |it| {
            it.devices
                .iter()
                .find(|it| it.name == "Phone")
                .map(|it| it.id.clone())
        })
        .await;

    let sent_id = laptop
        .node
        .send_files(&phone_id, write_files(laptop.home.path()))
        .await
        .unwrap();

    let invite = phone
        .wait_for("an invite", |it| it.invites.first().cloned())
        .await;
    assert_eq!(invite.sender, "Laptop");
    assert_eq!(invite.file_count, 2);
    phone.node.accept_invite(&invite.id).await.unwrap();

    let received = phone
        .wait_for("the received transfer", |it| {
            it.transfers
                .iter()
                .find(|it| it.state == TransferState::Completed)
                .cloned()
        })
        .await;
    assert_eq!(received.direction, TransferDirection::Incoming);
    laptop
        .wait_for("the delivery", |it| {
            it.transfers
                .iter()
                .find(|it| it.id == sent_id && it.state == TransferState::Completed)
                .map(drop)
        })
        .await;

    let saved = |name: &str| {
        received
            .saved_paths
            .iter()
            .map(Path::new)
            .find(|path| path.ends_with(name))
            .unwrap_or_else(|| panic!("{name} is missing from {:?}", received.saved_paths))
            .to_path_buf()
    };
    let cover = std::fs::read(saved("album/nested/cover.bin")).unwrap();
    assert!(cover.iter().all(|byte| *byte == 7) && cover.len() == 3_000_000);
    assert_eq!(
        std::fs::read_to_string(saved("заметка.txt")).unwrap(),
        "привет"
    );

    laptop.node.shutdown().await.unwrap();
    phone.node.shutdown().await.unwrap();
}

#[tokio::test(flavor = "multi_thread")]
async fn declined_invite_reaches_the_sender() {
    let (laptop, phone) = paired_peers().await;
    let laptop_id = phone
        .wait_for("the laptop to be paired", |it| {
            it.devices
                .iter()
                .find(|it| it.name == "Laptop")
                .map(|it| it.id.clone())
        })
        .await;
    phone
        .node
        .send_files(&laptop_id, write_files(phone.home.path()))
        .await
        .unwrap();
    let invite = laptop
        .wait_for("an invite", |it| it.invites.first().cloned())
        .await;
    laptop.node.decline_invite(&invite.id).await.unwrap();
    phone
        .wait_for("the decline", |it| {
            it.transfers
                .iter()
                .find(|it| it.state == TransferState::Declined)
                .map(drop)
        })
        .await;
}

#[tokio::test(flavor = "multi_thread")]
async fn delivers_text_without_saving_a_file() {
    const TEXT: &str = "Код от двери: 4815\nВторая строка";
    let (laptop, phone) = paired_peers().await;
    let phone_id = laptop
        .wait_for("the phone to be paired", |it| {
            it.devices.first().map(|it| it.id.clone())
        })
        .await;

    let sent_id = laptop.node.send_text(&phone_id, TEXT).await.unwrap();
    let invite = phone
        .wait_for("an invite", |it| it.invites.first().cloned())
        .await;
    assert!(invite.text_preview.unwrap().starts_with("Код от двери"));
    phone.node.accept_invite(&invite.id).await.unwrap();

    let is_delivered = |it: &Transfer| {
        it.is_text && it.state == TransferState::Completed && it.text.as_deref() == Some(TEXT)
    };
    let received = phone
        .wait_for("the text", |it| {
            it.transfers.iter().find(|it| is_delivered(it)).cloned()
        })
        .await;
    assert!(received.saved_paths.is_empty());
    laptop
        .wait_for("the delivery", |it| {
            let mut transfers = it.transfers.iter();
            transfers
                .find(|it| it.id == sent_id && is_delivered(it))
                .map(drop)
        })
        .await;
}

#[tokio::test(flavor = "multi_thread")]
async fn a_broadcast_reaches_several_devices_by_code() {
    let host = Peer::start("Host").await;
    let guests = [Peer::start("First").await, Peer::start("Second").await];
    let files = write_files(host.home.path());
    let code = host.node.start_broadcast(files.clone()).await.unwrap();
    assert!(host.node.start_broadcast(files).await.is_err());

    for guest in &guests {
        guest.node.receive_by_code(&code).await.unwrap();
        let received = guest
            .wait_for("the broadcast files", |it| {
                it.transfers
                    .iter()
                    .find(|it| it.state == TransferState::Completed)
                    .cloned()
            })
            .await;
        assert!(received.is_by_code);
        assert!(received.saved_paths.iter().any(|it| it.contains("album")));
    }
    let broadcast = host
        .wait_for("both downloads to be counted", |it| {
            it.broadcast.clone().filter(|it| it.downloads == 2)
        })
        .await;
    assert_eq!(broadcast.code.as_ref(), Some(&code));

    host.node.stop_broadcast().await;
    host.wait_for("the broadcast to end", |it| {
        it.broadcast.is_none().then_some(())
    })
    .await;
}
