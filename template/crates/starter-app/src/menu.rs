//! A menu of the app's own: at a right click, or dropped down from a
//! pill. A small card at the pointer, kept inside the window, over a
//! clear sheet any click or Escape puts away. Each choice has an icon
//! before its words, choices of one kind stand together with a line
//! between the groups, and the card is as wide as its longest choice.
//!
//! It fades in over `MENU_IN` and out over `MENU_OUT`, where it stands: what was closed
//! is kept for that moment and drawn once more, taking no click. Both are
//! drawn off the menu's own clock (`Menu::born`, `Menus::gone`), on the
//! card itself, so a row keeps its id from coming to going. The
//! toolkit's own popover has no way out but at once, which is why this
//! is the app's.

use std::time::{Duration, Instant};

use gpui::prelude::FluentBuilder as _;
use gpui::*;
use gpui_component::{h_flex, v_flex, ActiveTheme as _, Icon, Sizable as _};

use crate::widgets::Lights as _;
use crate::widgets::{swallow_click, MENU_IN, MENU_OUT};

/// One line of a menu.
#[derive(Clone)]
pub enum Entry {
    /// A choice: what it is answered by, its icon, its words, and whether
    /// its icon is a picture in its own colors (a flag) rather than an
    /// icon in the ink.
    Choice { id: SharedString, icon: &'static str, label: SharedString, picture: bool, chosen: bool },
    /// The line between two groups.
    Rule,
}

impl Entry {
    pub fn choice(id: impl Into<SharedString>, icon: &'static str, label: impl Into<SharedString>) -> Self {
        Entry::Choice { id: id.into(), icon, label: label.into(), picture: false, chosen: false }
    }
}

#[derive(Clone)]
pub struct Menu {
    /// Which menu it is, for the view that answers its choices.
    pub what: &'static str,
    pub at: Point<Pixels>,
    /// The control it drops from, where that stood as it opened, and what keeps it there since.
    under: Option<Bounds<Pixels>>,
    hung: Hung,
    /// Its least width, where it drops from a control: as wide as the
    /// control, or its rows' where they are wider.
    pub least: Option<Pixels>,
    /// Its right edge stands on the control's (`show_under_end`).
    ends: bool,
    pub entries: Vec<Entry>,
    /// When it was first drawn: its coming is drawn off this, from the
    /// frame it first shows, as an animation's would be.
    pub born: std::cell::Cell<Option<Instant>>,
}

/// A view's menu: the one open, and the one going out.
#[derive(Default)]
pub struct Menus {
    pub open: Option<Menu>,
    pub gone: Option<(Menu, Instant)>,
}

impl Menus {
    pub fn show(&mut self, what: &'static str, at: Point<Pixels>, entries: Vec<Entry>) {
        self.open = Some(Menu { what, at, under: None, hung: Hung::default(), least: None, ends: false, entries, born: Default::default() });
    }

    /// The same, dropped from under a control that stands at `under`
    /// (`widgets::anchor`): its top left a little below the control's
    /// bottom left, as wide as the control at least. A list a control
    /// drops comes from the control, never from where the pointer pressed.
    pub fn show_under(&mut self, what: &'static str, under: Bounds<Pixels>, entries: Vec<Entry>) {
        self.show(what, point(under.origin.x, under.bottom() + px(4.)), entries);
        if let Some(m) = self.open.as_mut() {
            m.least = Some(under.size.width);
            m.under = Some(under);
        }
    }

    /// The same, its right edge on the control's: one at a card's right end,
    /// whose list may be wider than it.
    pub fn show_under_end(&mut self, what: &'static str, under: Bounds<Pixels>, entries: Vec<Entry>) {
        self.show_under(what, under, entries);
        if let Some(m) = self.open.as_mut() {
            m.ends = true;
        }
    }

    /// Put the open menu away, keeping it for its going.
    pub fn close<V: 'static>(&mut self, cx: &mut Context<V>) {
        if let Some(m) = self.open.take() {
            self.gone = Some((m, Instant::now()));
            cx.spawn(async move |this, cx| {
                cx.background_executor().timer(MENU_OUT + Duration::from_millis(20)).await;
                let _ = this.update(cx, |_, cx| cx.notify());
            })
            .detach();
        }
    }

    /// The menu drawn now: the open one, or the one still going out. A
    /// place that draws only its own kind asks this whose it is, never
    /// `open` and `gone` apart: the one gone is kept long after it went,
    /// and asked apart, a place whose menu had once closed drew every
    /// later one, a menu of another window's too.
    pub fn drawn(&self) -> Option<&Menu> {
        self.open.as_ref().or_else(|| self.gone.as_ref().filter(|(_, at)| at.elapsed() < MENU_OUT).map(|(m, _)| m))
    }

    /// What to draw over the view: the open menu, or the one going out.
    /// `pick` answers a choice with the menu's `what` and the choice's id.
    #[allow(clippy::type_complexity)]
    pub fn render<V: 'static>(&self, pick: std::rc::Rc<dyn Fn(&mut V, &'static str, SharedString, &mut Window, &mut Context<V>)>, close: std::rc::Rc<dyn Fn(&mut V, &mut Context<V>)>, cx: &mut Context<V>) -> Option<AnyElement> {
        if let Some(m) = &self.open {
            return Some(card(m, None, pick, close, cx));
        }
        let (m, at) = self.gone.as_ref()?;
        (at.elapsed() < MENU_OUT).then(|| card(m, Some(at.elapsed()), pick, close, cx))
    }
}

#[allow(clippy::type_complexity)]
fn card<V: 'static>(m: &Menu, going: Option<Duration>, pick: std::rc::Rc<dyn Fn(&mut V, &'static str, SharedString, &mut Window, &mut Context<V>)>, close: std::rc::Rc<dyn Fn(&mut V, &mut Context<V>)>, cx: &mut Context<V>) -> AnyElement {
    let theme = cx.theme().clone();
    let what = m.what;
    let rows = m.entries.iter().map(|e| match e.clone() {
        Entry::Rule => div().h(px(1.)).mx(px(8.)).my(px(4.)).bg(theme.border).into_any_element(),
        Entry::Choice { id, icon, label, picture, chosen } => {
            let pick = pick.clone();
            let id2 = id.clone();
            h_flex()
                .id(ElementId::Name(format!("menu-{what}-{id}").into()))
                .h(px(28.))
                .px(px(10.))
                .gap(px(9.))
                .items_center()
                .rounded(px(6.))
                .text_size(px(13.))
                .text_color(theme.popover_foreground)
                .cursor_pointer()
                // In the dark appearance the palette's hover is a shade off
                // the card and cannot be seen: a wash of the ink is.
                .relative()
                // On a menu going too, so the row pressed goes as it was.
                .lights(format!("menu-{what}-{id}"), theme.foreground.opacity(0.07))
                .map(|d| if picture { d.child(img(icon).w(px(17.)).h(px(12.)).flex_shrink_0()) } else { d.child(Icon::default().path(icon).with_size(px(15.)).text_color(theme.muted_foreground)) })
                .child(div().flex_1().child(label))
                .when(chosen, |d| d.child(Icon::default().path("icons/check.svg").with_size(px(14.)).text_color(theme.link)))
                .when(going.is_none(), |d| {
                    d.on_click(cx.listener(move |this, _, window, cx| {
                        swallow_click(window, cx);
                        pick(this, what, id2.clone(), window, cx)
                    }))
                })
                .into_any_element()
        }
    });
    let body = v_flex()
        .min_w(m.least.unwrap_or(px(160.)).max(px(160.)))
        .p(px(5.))
        .rounded(px(10.))
        .border_1()
        .border_color(theme.border)
        .bg(theme.popover)
        .occlude()
        .children(rows);
    // Both ways drawn off the menu's own clock on the card, never in an
    // animation's box with an id, which would give every row a new id as
    // the menu came to rest or began to go (`docs/design.md`, A motion
    // keeps no id). The card is solid before its shadow comes, and the
    // shadow goes first (`widgets::lift`).
    let (t, moving) = match going {
        None => {
            let born = m.born.get().unwrap_or_else(|| {
                let now = Instant::now();
                m.born.set(Some(now));
                now
            });
            crate::widgets::run(born, MENU_IN)
        }
        Some(gone) => {
            let left = 1. - (gone.as_secs_f32() / MENU_OUT.as_secs_f32()).min(1.);
            (left, left > 0.)
        }
    };
    let (solid, shadow) = crate::widgets::lift(t);
    let body = body.shadow(crate::widgets::float_shadow_at(&theme, shadow)).opacity(solid).when(moving, |d| d.child(crate::widgets::next_frame())).into_any_element();
    let loose = close.clone();
    let sheet = div().absolute().inset_0();
    let sheet = match going {
        // A press anywhere off the card puts it away; the pointer's hover
        // beside the card is not taken (`widgets::press_off`).
        None => crate::widgets::press_off(sheet.id("menu-sheet"), cx.listener({
            let close = close.clone();
            move |this, _, _, cx| close(this, cx)
        }))
        .into_any_element(),
        Some(_) => sheet.into_any_element(),
    };
    div()
        .absolute()
        .inset_0()
        .child(sheet)
        // Kept inside the window, so the room at its right is the room at its left. One
        // that ends with its control has its right edge on the control's.
        .child(anchored().map(|a| match m.under.filter(|_| m.ends).map(|u| m.hung.bounds(u)) {
            Some(u) => a.anchor(Anchor::TopRight).position(point(u.right(), u.bottom() + px(4.))),
            None => a.position(m.hung.moved(m.at)),
        }).hangs(&m.hung, m.under.map_or(Hook::Point(m.at), Hook::Control), crate::widgets::told(cx, move |this, _, cx| loose(this, cx))).snap_to_window_with_margin(px(8.)).child(body))
        .into_any_element()
}
