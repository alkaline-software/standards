//! The notices of what Starter is made with (`scripts/licenses.R` gathers
//! them), carried in the app and shown from About.

static NOTICES: &[u8] = include_bytes!("../assets/licenses.txt");

/// Written down where nothing of the person's is, and opened. A product that
/// shows files itself opens them in a tab of its own.
pub fn show() {
    let path = starter_core::paths::cache_dir().join("licenses.txt");
    let _ = starter_core::paths::ensure_dirs();
    if std::fs::metadata(&path).map(|m| m.len()).ok() == Some(NOTICES.len() as u64) || std::fs::write(&path, NOTICES).is_ok() {
        crate::sys::open(&path.to_string_lossy());
    }
}
