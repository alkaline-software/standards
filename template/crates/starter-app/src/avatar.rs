//! The person's picture and name, at the sidebar's foot, at the rail's and
//! in General. They are the studio's, kept once for every app in
//! `~/.alkaline/you/` (`starter_core::you`): set here, every app shows
//! them, and set in another app, they are here when a window next comes to
//! the front.

use std::cell::Cell;
use std::path::{Path, PathBuf};

use gpui::*;
use gpui_component::input::{InputEvent, InputState};
use gpui_component::{Icon, Sizable as _};

use starter_core::you::{self, You};

use crate::i18n::t;
use crate::settings::Said;
use crate::shell::{Shell, PICTURE};

/// The person as the window draws them.
#[derive(Default)]
pub(crate) struct Person {
    pub you: You,
    /// The picture's file at the size it is drawn, looked for as the person
    /// is read and never at a draw.
    disc: Option<PathBuf>,
    /// The first of the account's names, for a person who gave none.
    account: String,
    /// The name's field in General. It belongs to the settings' window, and
    /// is made and let go with it.
    pub field: Option<Entity<InputState>>,
    /// What the last press could not do, until the next, and where its note
    /// is in its time (`settings::passing`).
    pub refused: Option<Refused>,
    pub said: Cell<Said>,
}

/// What of the person could not be kept, and why.
pub(crate) enum Refused {
    Picture(String),
    Name(String),
}

impl Person {
    pub fn load() -> Self {
        let mut person = Self { account: crate::sys::user_first_name(), ..Self::default() };
        person.take(you::read());
        person
    }

    fn take(&mut self, you: You) {
        self.disc = you.picture_at(PICTURE as u32);
        self.you = you;
    }

    /// The name they gave, or the first of the account's.
    pub fn name(&self) -> &str {
        if self.you.name.is_empty() { &self.account } else { &self.you.name }
    }

    /// The letter that stands for them where there is no picture.
    fn initial(&self) -> Option<String> {
        self.name().chars().next().map(|c| c.to_uppercase().to_string())
    }

    fn refuse(&mut self, what: Refused) {
        self.refused = Some(what);
        self.said.set(Said::New);
    }

    /// The picture on its disc, or the name's first letter on the accent.
    pub fn avatar(&self, theme: &gpui_component::Theme) -> Div {
        let disc = div().size(px(PICTURE)).flex_shrink_0().rounded_full();
        if let Some(path) = self.disc.clone() {
            return disc.child(img(path).size(px(PICTURE)).rounded_full().object_fit(ObjectFit::Cover));
        }
        let disc = disc.bg(theme.primary).flex().items_center().justify_center().text_size(px(PICTURE * 0.46)).font_weight(FontWeight::SEMIBOLD).text_color(theme.primary_foreground);
        match self.initial() {
            Some(letter) => disc.child(letter),
            None => disc.child(Icon::default().path("icons/user.svg").with_size(px(17.)).text_color(theme.primary_foreground)),
        }
    }
}

/// That file kept as the person's picture, or none. Slow for a large
/// photograph: called off the window's thread.
fn keep_picture(from: Option<&Path>) -> Result<You, String> {
    let read = from.map(crate::browser::readable).transpose()?;
    you::set_picture(read.as_ref().map(|r| r.0.as_path()))
}

impl Shell {
    /// The person read again, as another app may have changed them: when a
    /// window comes to the front.
    pub(crate) fn read_you(&mut self, cx: &mut Context<Self>) {
        let you = you::read();
        if you == self.person.you {
            return;
        }
        let name = you.name.clone();
        self.person.take(you);
        // The field's words change in the window it belongs to, and only
        // when they differ from what it holds.
        if let (Some(field), Some(handle)) = (self.person.field.clone(), self.settings) {
            cx.defer(move |cx| {
                let _ = handle.update(cx, |_, window, cx| {
                    field.update(cx, |s, cx| {
                        if s.value().trim() != name {
                            s.set_value(name, window, cx);
                        }
                    })
                });
            });
        }
        cx.notify();
    }

    /// Ask for a picture in the file browser, and keep it.
    pub(crate) fn pick_picture(&mut self, cx: &mut Context<Self>) {
        let chosen = crate::browser::picture(cx);
        cx.spawn(async move |this, cx| {
            let Some(from) = chosen.await else { return };
            let _ = this.update(cx, |this, cx| this.use_picture(Some(from), cx));
        })
        .detach();
    }

    /// That file kept as the person's picture, or none. One that cannot be
    /// says so beside the row's name, and the picture before it stays.
    pub(crate) fn use_picture(&mut self, from: Option<PathBuf>, cx: &mut Context<Self>) {
        let kept = cx.background_spawn(async move { keep_picture(from.as_deref()) });
        cx.spawn(async move |this, cx| {
            let kept = kept.await;
            let _ = this.update(cx, |this, cx| {
                match kept {
                    // The picture alone: the name may have been written in
                    // meanwhile.
                    Ok(you) => {
                        let name = this.person.you.name.clone();
                        this.person.take(You { name, ..you });
                        this.person.refused = None;
                    }
                    Err(why) => this.person.refuse(Refused::Picture(why)),
                }
                cx.notify();
            });
        })
        .detach();
    }

    /// The name's field; each change is kept as it is typed.
    pub(crate) fn name_field(&mut self, window: &mut Window, cx: &mut Context<Self>) -> Entity<InputState> {
        if let Some(field) = &self.person.field {
            return field.clone();
        }
        let (account, given) = (self.person.account.clone(), self.person.you.name.clone());
        let field = cx.new(|cx| {
            let mut s = InputState::new(window, cx).placeholder(if account.is_empty() { t("Your name").to_string() } else { account });
            s.set_value(given, window, cx);
            s
        });
        cx.subscribe_in(&field, window, |this, field, ev: &InputEvent, _, cx| {
            if let InputEvent::Change = ev {
                let name = field.read(cx).value().trim().to_string();
                if name != this.person.you.name {
                    match you::set_name(&name) {
                        Ok(()) => this.person.refused = None,
                        Err(why) => this.person.refuse(Refused::Name(why)),
                    }
                    this.person.you.name = name;
                    cx.notify();
                }
            }
        })
        .detach();
        self.person.field = Some(field.clone());
        field
    }
}

#[cfg(test)]
mod tests {
    use super::{keep_picture, you, Person, You, PICTURE};

    #[test]
    fn a_person_with_no_name_has_the_accounts() {
        let mut person = Person { account: "Ana".into(), ..Person::default() };
        assert_eq!((person.name(), person.initial().as_deref()), ("Ana", Some("A")));
        person.take(You { name: "émile".into(), picture: None });
        assert_eq!((person.name(), person.initial().as_deref()), ("émile", Some("É")));
        person.take(You { name: "小明".into(), picture: None });
        assert_eq!(person.initial().as_deref(), Some("小"));
        assert_eq!(Person::default().initial(), None);
    }

    /// The disc is drawn from the copy made for its size, and a file that is
    /// no picture is refused with the one before it still there. One test:
    /// the folder is read from the environment, which tests side by side
    /// would share.
    #[test]
    fn a_picture_is_kept_and_what_is_none_is_refused() {
        let dir = std::env::temp_dir().join(format!("starter-person-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        std::env::set_var("ALKALINE_YOU", dir.join("you"));
        let (wide, words) = (dir.join("wide.png"), dir.join("words.png"));
        image::RgbImage::from_pixel(300, 200, image::Rgb([200, 40, 90])).save(&wide).unwrap();
        std::fs::write(&words, "no picture").unwrap();

        let mut person = Person::default();
        person.take(keep_picture(Some(&wide)).unwrap());
        let disc = person.disc.clone().unwrap();
        assert_eq!(image::image_dimensions(&disc).unwrap(), (PICTURE as u32 * 2, PICTURE as u32 * 2));

        assert!(keep_picture(Some(&words)).is_err());
        assert_eq!(you::read(), person.you);
        assert!(disc.is_file());

        person.take(keep_picture(None).unwrap());
        assert_eq!((person.disc, disc.exists()), (None, false));
        std::env::remove_var("ALKALINE_YOU");
        std::fs::remove_dir_all(&dir).unwrap();
    }
}
