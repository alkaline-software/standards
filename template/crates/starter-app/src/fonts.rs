//! The faces the window carries, and which face each place uses.
//!
//! The chrome is the system's face and is never set here. The app's name
//! (the sidebar's wordmark, About's title card) is Optima where the
//! system has it, else Belleza, a free face with the same flared strokes,
//! carried for Windows and Linux. A product whose content is words carries
//! here the faces a new install is set in, each a static file a weight with
//! its license beside it in `assets/fonts/`: handed a variable font, gpui
//! holds one face of it and draws every bold as regular. Every other face
//! its settings offer is fetched when its tile is pressed
//! (`starter_core::faces`) and read from its file from then on.

use std::borrow::Cow;

use gpui::{App, Global, SharedString};

const FACES: &[&[u8]] = &[include_bytes!("../assets/fonts/Belleza-Regular.ttf")];

/// The fetched faces read in, by key.
static FETCHED: std::sync::RwLock<Vec<&'static str>> = std::sync::RwLock::new(Vec::new());

fn fetched(key: &str) -> bool {
    FETCHED.read().unwrap_or_else(|e| e.into_inner()).contains(&key)
}

/// Whether a face can be set: one carried or the system's, or a fetched
/// one whose files are read in. A tile asks, and draws a face that is not
/// with the arrow to fetch it.
#[allow(dead_code)] // for a settings page of faces; the template has none
pub fn ready(key: &str) -> bool {
    starter_core::faces::pack(key).is_none_or(|p| fetched(p.key))
}

/// A fetched face's files read in: each mapped for as long as the app
/// runs, as the carried ones are in the binary, and handed to the text
/// system. Does nothing for a face already read in.
pub fn add_fetched(key: &str, cx: &mut App) {
    let Some(pack) = starter_core::faces::pack(key) else { return };
    if fetched(pack.key) {
        return;
    }
    let faces: Vec<Cow<'static, [u8]>> = starter_core::faces::files(pack.key).iter().filter_map(|path| map(path)).map(Cow::Borrowed).collect();
    if faces.is_empty() {
        return;
    }
    if let Err(e) = cx.text_system().add_fonts(faces) {
        eprintln!("starter: {key} did not load: {e}");
        return;
    }
    FETCHED.write().unwrap_or_else(|e| e.into_inner()).push(pack.key);
}

/// A face's file mapped and never let go: the text system reads it in
/// place, as it reads a carried face, and the system pages in what is
/// drawn. Nothing writes over a fetched face's file (`faces::fetch`).
fn map(path: &std::path::Path) -> Option<&'static [u8]> {
    let file = std::fs::File::open(path).ok()?;
    // SAFETY: the file is the app's own and is never written or truncated
    // once it is in its folder; a pack fetched again is a new folder.
    let mapped = unsafe { memmap2::Mmap::map(&file) }.ok()?;
    Some(&Box::leak(Box::new(mapped))[..])
}

/// What the system has of the faces wanted, found once at start: asked
/// as the window draws, it held every frame.
struct Found {
    wordmark: SharedString,
    kanji: Option<SharedString>,
}

impl Global for Found {}

/// Load the carried faces and the fetched ones that are here, and find
/// the system's. Called once at start.
/// Each face wanted is asked for by its family's name
/// (`sys::has_font_family`): listing every installed family took 120 ms
/// of every launch on a Mac with about 300. Where the system cannot be
/// asked so, the families are listed.
pub fn install(cx: &mut App) {
    let faces = FACES.iter().map(|b| Cow::Borrowed(*b)).collect();
    if let Err(e) = cx.text_system().add_fonts(faces) {
        eprintln!("starter: the carried faces did not load: {e}");
    }
    for key in starter_core::faces::here() {
        add_fetched(key, cx);
    }
    let mut listed: Option<Vec<String>> = None;
    let mut has = |face: &str| crate::sys::has_font_family(face).unwrap_or_else(|| listed.get_or_insert_with(|| cx.text_system().all_font_names()).iter().any(|n| n == face));
    let wordmark = if has("Optima") { "Optima".into() } else { "Belleza".into() };
    let kanji = KANJI_FACES.iter().find(|f| has(f)).map(|f| SharedString::from(*f));
    cx.set_global(Found { wordmark, kanji });
}

/// The face a Japanese name's kanji is set in on About: a Mincho, the
/// first the system has. Each system's own and never carried: a face with
/// kanji in it is a large file for two characters.
const KANJI_FACES: &[&str] = &["Hiragino Mincho ProN", "Hiragino Mincho Pro", "Yu Mincho", "YuMincho", "Noto Serif JP", "Noto Serif CJK JP"];

pub fn kanji_family(cx: &App) -> Option<SharedString> {
    cx.global::<Found>().kanji.clone()
}

/// The app's name's face. Optima has only regular and bold, so the
/// wordmark draws its regular twice half a pixel apart for a weight
/// between (`widgets::wordmark`).
pub fn wordmark_family(cx: &App) -> SharedString {
    cx.global::<Found>().wordmark.clone()
}
