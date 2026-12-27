use std::borrow::Cow;

use gpui_kit::assets::{Assets, icon_assets};
use gpui_kit::{AssetSource, Result, SharedString};

icon_assets!(
    ExtraIcons,
    [
        ArrowDown,
        ArrowLeft,
        ArrowUp,
        ArrowUpDown,
        Cast,
        Check,
        Copy,
        EllipsisVertical,
        File,
        Folder,
        LoaderCircle,
        MessageSquareText,
        Monitor,
        Moon,
        Pencil,
        Plus,
        RotateCw,
        Search,
        Settings,
        ShieldCheck,
        Smartphone,
        Sun,
        SunMoon,
        Trash,
        TriangleAlert,
        X
    ]
);

pub struct AppAssets;

impl AssetSource for AppAssets {
    fn load(&self, path: &str) -> Result<Option<Cow<'static, [u8]>>> {
        match ExtraIcons.load(path)? {
            Some(icon) => Ok(Some(icon)),
            None => Assets.load(path),
        }
    }

    fn list(&self, path: &str) -> Result<Vec<SharedString>> {
        let mut paths = Assets.list(path)?;
        paths.extend(ExtraIcons.list(path)?);
        Ok(paths)
    }
}
