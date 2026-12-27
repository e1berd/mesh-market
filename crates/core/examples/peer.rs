use std::path::PathBuf;
use std::time::Duration;

use anyhow::{Context, Result};
use hopline_core::{Hopline, NodeConfig, Snapshot};

const USAGE: &str = "usage: peer <home> <name> [file to send]";

#[tokio::main]
async fn main() -> Result<()> {
    let mut args = std::env::args().skip(1);
    let home = PathBuf::from(args.next().context(USAGE)?);
    let name = args.next().context(USAGE)?;
    let file = args.next().map(PathBuf::from);

    let node = Hopline::start(NodeConfig {
        data_dir: home.join("data"),
        receive_dir: home.join("received"),
        default_name: Some(name),
    })
    .await?;

    let known = |it: &Snapshot| it.devices.first().map(|it| it.id.clone());
    if known(&node.snapshot()).is_none() && std::env::var_os("PEER_SHOW_CODE").is_some() {
        println!("code {}", node.open_pairing().await?);
    } else if known(&node.snapshot()).is_none() {
        let nearby = wait_for(&node, |it| it.nearby.first().cloned()).await?;
        println!("pairing with {} ({})", nearby.name, nearby.code);
        while let Err(error) = node.pair_nearby(&nearby.id).await {
            eprintln!("retrying: {error:#}");
            tokio::time::sleep(Duration::from_secs(1)).await;
        }
    }
    let device = wait_for(&node, known).await?;
    println!("paired");
    if let Some(file) = file {
        node.send_files(&device, vec![file]).await?;
    }

    let mut snapshots = node.subscribe();
    loop {
        let snapshot = snapshots.borrow_and_update().clone();
        for invite in &snapshot.invites {
            println!("accepting {:?}", invite.file_names);
            node.accept_invite(&invite.id).await?;
        }
        for transfer in &snapshot.transfers {
            println!("{:?} {:?}", transfer.file_names, transfer.state);
        }
        snapshots.changed().await?;
    }
}

async fn wait_for<T>(node: &Hopline, find: impl Fn(&Snapshot) -> Option<T>) -> Result<T> {
    let mut snapshots = node.subscribe();
    loop {
        if let Some(found) = find(&snapshots.borrow_and_update()) {
            return Ok(found);
        }
        snapshots.changed().await?;
    }
}
