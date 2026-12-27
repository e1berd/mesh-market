use std::path::PathBuf;

use anyhow::{Context, Result, bail};
use hopline_core::{Hopline, NodeConfig};

const USAGE: &str = "usage: by_code <home> (share <file> | receive <code>)";

#[tokio::main]
async fn main() -> Result<()> {
    let mut args = std::env::args().skip(1);
    let home = PathBuf::from(args.next().context(USAGE)?);
    let action = args.next().context(USAGE)?;
    let subject = args.next().context(USAGE)?;

    let node = Hopline::start(NodeConfig {
        data_dir: home.join("data"),
        receive_dir: home.join("received"),
        default_name: None,
    })
    .await?;
    match action.as_str() {
        "share" => println!("{}", node.start_broadcast(vec![subject.into()]).await?),
        "receive" => drop(node.receive_by_code(&subject).await?),
        _ => bail!(USAGE),
    }

    let mut snapshots = node.subscribe();
    loop {
        let snapshot = snapshots.borrow_and_update().clone();
        if let Some(broadcast) = &snapshot.broadcast {
            eprintln!("{} done, {} now", broadcast.downloads, broadcast.active);
        }
        for transfer in &snapshot.transfers {
            eprintln!("{:?} {:?}", transfer.file_names, transfer.state);
        }
        snapshots.changed().await?;
    }
}
