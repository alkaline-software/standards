//! The main window: one view (`Shell`) that draws the frame, the sidebar
//! on it, and the content as a card with rounded corners. It also holds
//! what the settings window draws (`settings.rs`), so a change shows in
//! both windows at once.
//!
//! The page is a sample of every pattern the standard names, each drawn
//! by the shared helpers (`widgets.rs`): the buttons, a choice, a switch,
//! a fold, a working mark on the window's clock, a list in a box that
//! keeps its own scroll gesture, and a right-click menu. A product
//! replaces the page and keeps the frame.

use std::cell::{Cell, RefCell};
use std::rc::Rc;
use std::time::{Duration, Instant};

use gpui::prelude::FluentBuilder as _;
use gpui::*;
use gpui_component::scroll::ScrollableElement as _;
use gpui_component::tooltip::ManagedTooltipExt as _;
use gpui_component::{h_flex, v_flex, ActiveTheme as _, Icon, IconName, Sizable as _};

use starter_core::config::Config;
use starter_core::update;

use crate::ambient::{self, Ambient};
use crate::avatar::Person;
use crate::i18n::{count, t, tf};
use crate::menu::{Entry, Menus};
use crate::scroll::Scrollers;
use settings_panel::Said;
use crate::ui_state::{Rect, UiState};
use crate::widgets::{choice_pill, hover_layer, lit, page_in, round_corners, small_pill, tip, Fig, Glide, Motion, Press, SLIDE};

actions!(starter, [ToggleSidebar, OpenSettings, Escape]);

/// The key context of the main window.
pub const KEY_CONTEXT: &str = "Shell";

/// The window's ground shows this far around the card.
pub const FRAME: Pixels = px(4.);
/// The card's corner: the window's less the frame's band, so the two
/// curves run side by side. Off a Mac the window's corner is small.
pub const CARD_R: Pixels = px(if cfg!(target_os = "macos") { 12. } else { 4. });
/// The card's top strip, where the traffic lights and the strip's buttons
/// stand on one line.
pub const TITLEBAR_H: Pixels = px(48.);
/// The room the traffic lights take at the window's left, in their row.
const TRAFFIC_W: Pixels = px(85.);
const STRIP_BTN: Pixels = px(26.);
pub const SIDEBAR_W: Pixels = px(268.);
/// The rail, the sidebar folded: a column at the window's left with the
/// traffic lights stacked at its head on a Mac, then the strip's buttons,
/// a rule and the sidebar's own, each a square on one pitch, and the
/// person's picture at its foot.
pub const RAIL_W: Pixels = px(56.);
const RAIL_ENTRY: Pixels = px(36.);
const RAIL_GAP: Pixels = px(4.);
/// The first rail button's top: under the lights' column on a Mac;
/// elsewhere, with no lights to clear, as far down as the strip's row.
const RAIL_TOP: Pixels = px(if cfg!(target_os = "macos") { 92. } else { 9. });
/// The sidebar's grid (the standard's design document, The sidebar's
/// columns), from a card's inner edge: the gutter around the cards, the icon
/// column and how far in it is, the room before a row's words, and how far
/// in a row's plate is.
const SIDE_GUTTER: f32 = 8.;
const SIDE_LEAD: f32 = 7.;
const SIDE_COL: f32 = 22.;
const SIDE_GAP: f32 = 6.;
const SIDE_INSET: f32 = 4.;
const SIDE_BAND: f32 = 36.;
/// The person's picture, at the sidebar's foot, at the rail's and in
/// General (one of `you::SIZES`).
pub(crate) const PICTURE: f32 = 28.;
/// Everything readable sits in one column this wide, centered.
const CONTENT_W: Pixels = px(640.);
/// The least the window is dragged to.
pub const MIN_W: Pixels = px(720.);

/// How long a working mark takes to go round once.
const TURN: Duration = Duration::from_millis(1100);
/// Start and Stop's pill, and the mark at work beside it: each one width
/// in both states and every language, so the press moves nothing.
const WORK_W: Pixels = px(104.);
const WORKING_W: Pixels = px(31.);

pub struct Shell {
    pub(crate) cfg: Config,
    pub(crate) motion: Motion,
    scrollers: Rc<Scrollers>,
    pub(crate) menus: Menus,
    /// Where each control that drops a menu was last drawn (`widgets::anchor`).
    pub(crate) anchors: crate::widgets::Anchors,
    focus: FocusHandle,
    ambient: Entity<Ambient>,
    /// The native window's ground as last set: AppKit is told of a change
    /// only, never at every frame.
    ground: Cell<Option<Hsla>>,
    sidebar_open: bool,
    /// The sidebar's coming or going: which, and when it began.
    side: Glide,
    /// The sidebar held this far out, for a picture of the fold half way.
    side_held: Option<f32>,
    side_scroll: ScrollHandle,
    /// Whether the sample's list is there; without it the sidebar shows
    /// what stands behind it (`empty.rs`).
    listed: bool,
    side_fig: Rc<RefCell<Fig>>,
    page_scroll: ScrollHandle,
    box_scroll: ScrollHandle,
    choice: &'static str,
    fold_open: bool,
    fold_h: Rc<Cell<f32>>,
    working: bool,
    /// The row a right click was on.
    pressed_row: Option<usize>,
    /// When the window's bounds were last written.
    bounds_saved: Option<Instant>,
    pub(crate) settings: Option<AnyWindowHandle>,
    pub(crate) settings_section: &'static str,
    pub(crate) settings_scroll: ScrollHandle,
    /// When the language was last changed: the settings fade into it.
    pub(crate) lang_at: Option<Instant>,
    pub(crate) update: UpdateRow,
    /// The person, as the studio keeps them for every app (`avatar.rs`).
    pub(crate) person: Person,
}

/// What the Updates row says: the button's words, in its fixed width, and
/// the note beside the row's name (`settings::line_noted`).
#[derive(Default)]
pub(crate) struct UpdateRow {
    pub checking: bool,
    pub found: Option<String>,
    /// An update is being fetched and put in place, from the press to the
    /// quit.
    pub installing: bool,
    /// While the download runs: how far, from 0 to 100; none once it is
    /// being put in place.
    pub progress: Option<u32>,
    /// How the last check the person asked for, or the last install,
    /// ended, until the next.
    pub outcome: Option<Outcome>,
    /// Where the note beside "Updates" is in its time
    /// (`settings::passing`); `New` again at each new answer.
    pub said: Cell<Said>,
}

/// How a check or an install ended, for the note beside the row's name;
/// a check's reason is in the note's tooltip.
#[derive(Clone)]
pub(crate) enum Outcome {
    UpToDate,
    CheckFailed(String),
    InstallFailed(String),
}

impl Shell {
    pub fn new(window: &mut Window, cx: &mut Context<Self>) -> Self {
        let ui = UiState::load();
        // The bounds are written as they change, at most every two seconds.
        cx.observe_window_bounds(window, |this, window, _| {
            if this.bounds_saved.is_none_or(|at| at.elapsed() > Duration::from_secs(2)) {
                this.bounds_saved = Some(Instant::now());
                this.save_ui(window);
            }
        })
        .detach();
        // The person read again as the window comes to the front: another
        // app may have changed them.
        cx.observe_window_activation(window, |this, window, cx| {
            if window.is_window_active() {
                this.read_you(cx);
            }
        })
        .detach();
        let shell = Self {
            cfg: Config::load(),
            motion: Motion::default(),
            scrollers: Default::default(),
            menus: Menus::default(),
            anchors: Default::default(),
            focus: cx.focus_handle(),
            ambient: cx.new(|_| Ambient::default()),
            ground: Cell::new(None),
            sidebar_open: ui.sidebar_open.unwrap_or(true),
            side: Glide::rest(if ui.sidebar_open.unwrap_or(true) { 1. } else { 0. }, SLIDE),
            side_held: None,
            side_scroll: ScrollHandle::new(),
            listed: true,
            side_fig: Default::default(),
            page_scroll: ScrollHandle::new(),
            box_scroll: ScrollHandle::new(),
            choice: "week",
            fold_open: false,
            fold_h: Rc::new(Cell::new(0.)),
            working: false,
            pressed_row: None,
            bounds_saved: None,
            settings: None,
            settings_section: crate::settings::SECTIONS[0].0,
            settings_scroll: ScrollHandle::new(),
            lang_at: None,
            update: UpdateRow::default(),
            person: Person::load(),
        };
        if shell.cfg.app.check_updates {
            shell.check_updates_later(cx);
        }
        shell
    }

    pub fn focus_handle(&self) -> &FocusHandle {
        &self.focus
    }

    /// What the window remembers, written now.
    pub fn save_ui(&self, window: &Window) {
        let mut ui = UiState::load();
        // `window_bounds()`, never `bounds()` (`ui_state.rs`).
        if let WindowBounds::Windowed(b) = window.window_bounds() {
            ui.window = Some(Rect { x: f32::from(b.origin.x), y: f32::from(b.origin.y), w: f32::from(b.size.width), h: f32::from(b.size.height) });
        }
        ui.sidebar_open = Some(self.sidebar_open);
        ui.save();
    }

    // -- the sidebar ----------------------------------------------------------

    pub fn toggle_sidebar(&mut self, window: &mut Window, cx: &mut Context<Self>) {
        // From as far as the move before had got, so a second press while
        // it moves turns it back without a jump.
        self.sidebar_open = !self.sidebar_open;
        self.side.head(if self.sidebar_open { 1. } else { 0. });
        self.save_ui(window);
        cx.notify();
    }

    /// How much of the sidebar is beside the content, from 0 to 1, on one
    /// eased clock that every term of the row's layout goes by.
    fn side_t(&self) -> f32 {
        if let Some(held) = self.side_held {
            return held;
        }
        self.side.now()
    }

    fn sidebar_moving(&self) -> bool {
        !self.side.done()
    }

    /// The frame's theme: the sidebar stands on the frame, which is a dark
    /// graphite in both appearances, so it draws with a dark theme's inks
    /// whatever the page is.
    fn frame_theme(&self, cx: &App) -> gpui_component::Theme {
        let mut theme = cx.theme().clone();
        // The ground is the frame's, so a color made to stand out from the
        // theme's ground stands out from the frame (`docs/design.md`, The
        // frame).
        theme.background = theme.title_bar;
        if !theme.mode.is_dark() {
            theme.foreground = rgb(0xF3F1EA).into();
            theme.muted_foreground = rgb(0xA09D94).into();
            theme.mode = gpui_component::theme::ThemeMode::Dark;
            let (accent, on) = crate::look::on_frame(&self.cfg.app.accent);
            theme.primary = Rgba::try_from(accent).map(Hsla::from).unwrap_or(theme.primary);
            theme.primary_foreground = Rgba::try_from(on).map(Hsla::from).unwrap_or(theme.primary_foreground);
            theme.link = theme.primary;
        }
        theme
    }

    /// The person's picture, at the sidebar's foot and at the rail's: it
    /// opens the settings on General, where it and the name are set. Where it
    /// stands is the caller's to say.
    fn picture(&self, id: &'static str, tip_at: gpui_component::Placement, theme: &gpui_component::Theme, cx: &mut Context<Self>) -> Stateful<Div> {
        let key = format!("shell-{id}");
        self.person
            .avatar(theme)
            .id(id)
            .cursor_pointer()
            .opacity(1. - 0.15 * lit(&key))
            .child(hover_layer(key))
            .managed_tooltip_at(tip_at, |window, cx| tip(t("Your picture and name"), window, cx))
            .on_click(cx.listener(|this, _, window, cx| {
                crate::widgets::swallow_click(window, cx);
                this.open_settings(Some("general"), window, cx)
            }))
    }

    /// The sidebar, at its own width whatever room it has in the row: the
    /// title row with the app's icon and name at its right, a card with a
    /// band and the list, and the foot with the person's picture and name.
    fn render_sidebar(&self, cx: &mut Context<Self>) -> AnyElement {
        let theme = self.frame_theme(cx);
        let frame = cx.theme().title_bar;
        let edge = theme.foreground.opacity(0.1);
        let ground = frame.blend(theme.foreground.opacity(0.03));
        self.scrollers.name(&self.side_scroll);
        // An icon centered in its column, and a row's words after it.
        let icon = |path: &'static str| div().w(px(SIDE_COL)).flex_shrink_0().flex().justify_center().child(Icon::default().path(path).with_size(px(15.)).text_color(theme.muted_foreground));
        let rows = (1..=30).map(|n| {
            h_flex()
                .id(("side-row", n as usize))
                .h(px(28.))
                .mx(px(SIDE_INSET))
                .px(px(SIDE_LEAD - SIDE_INSET))
                .gap(px(SIDE_GAP))
                .items_center()
                .rounded(px(7.))
                .text_size(px(13.))
                .text_color(theme.foreground.opacity(0.9))
                .relative()
                .bg(theme.foreground.opacity(0.08 * lit(&format!("shell-side-row-{n}"))))
                .child(hover_layer(format!("shell-side-row-{n}")))
                .child(icon("icons/file-text.svg"))
                .child(tf("Item {n}", &[("n", &n)]))
        });
        // With nothing in the list the card is never blank: a drawing and
        // what goes there, each fading as the other comes.
        let coming = self.motion.amount("side-nothing", !self.listed, cx);
        let bare = coming.unwrap_or(if self.listed { 0. } else { 1. });
        let nothing = (bare > 0.).then(|| crate::empty::nothing_in(&self.side_fig, t("Items go here…").into(), bare, ground, &theme, cx.entity_id()));
        let list = (bare < 1.).then(|| v_flex().id("side-list").size_full().overflow_y_scroll().track_scroll(&self.side_scroll).opacity(1. - bare).children(rows));
        let band = h_flex().h(px(SIDE_BAND)).flex_shrink_0().px(px(SIDE_LEAD)).gap(px(SIDE_GAP)).items_center().border_b_1().border_color(edge).text_size(px(13.)).font_weight(FontWeight::SEMIBOLD).text_color(theme.foreground).child(icon("icons/folder.svg")).child(t("Sidebar")).child(div().flex_1()).child(crate::widgets::kbd_hint("⌘B", &theme));
        let card = v_flex().mx(px(SIDE_GUTTER)).my(px(SIDE_GUTTER)).flex_1().min_h_0().rounded(px(10.)).border_1().border_color(edge).bg(ground).child(band).child(
            div()
                .relative()
                .flex_1()
                .min_h_0()
                .my(px(SIDE_INSET))
                .children(nothing)
                .children(list)
                .when(coming.is_some(), |d| d.child(crate::widgets::next_frame()))
                // What is cut says so: the list fades into the card at an
                // edge with more beyond it.
                .when(self.listed, |d| d.children(edge_fade(&self.side_scroll, ground, true)).children(edge_fade(&self.side_scroll, ground, false)).vertical_scrollbar(&self.side_scroll)),
        );
        // The picture's middle on the middle of the cards' icon column, by
        // the column's own measures, so the two never part.
        let foot = h_flex()
            .flex_shrink_0()
            .pl(px(SIDE_GUTTER + 1. + SIDE_LEAD + SIDE_COL / 2. - PICTURE / 2.))
            .pr(px(14.))
            .py(px(10.))
            .gap(px(10.))
            .items_center()
            .border_t_1()
            .border_color(edge)
            .child(self.picture("side-picture", gpui_component::Placement::Top, &theme, cx).relative())
            .child(crate::widgets::person_name(self.person.name().to_string(), 16., theme.foreground, cx).flex_1());
        let brand = h_flex().gap(px(5.)).items_center().child(img("icon/icon-128.png").size(px(31.)).flex_shrink_0()).child(crate::widgets::wordmark("Starter", 23.5, theme.link, cx));
        v_flex()
            .w(SIDEBAR_W)
            .h_full()
            .child(Self::drag_region(h_flex().h(TITLEBAR_H).flex_shrink_0().pt(px(2.) + FRAME).pr(px(16.)).justify_end().items_center()).child(brand))
            .child(card)
            .child(foot)
            .into_any_element()
    }

    /// The sidebar folded: what it has, each an entry with its tip at the
    /// right, under the lights and the strip's buttons. It is gone before
    /// the sidebar is half there, so the two are never read at once.
    fn render_rail(&self, cx: &mut Context<Self>) -> Option<AnyElement> {
        let shown = (1. - self.side_t() * 1.6).max(0.);
        if shown <= 0. {
            return None;
        }
        let theme = self.frame_theme(cx);
        let lit = theme.foreground.opacity(0.1);
        let mid = RAIL_W / 2.;
        let top = RAIL_TOP + (RAIL_ENTRY + RAIL_GAP) * 2. + px(12.);
        let rule = div().absolute().left(mid - px(12.)).top(top - px(7.)).w(px(24.)).h(px(1.)).bg(lit);
        let list = div()
            .id("rail-list")
            .absolute()
            .left(mid - RAIL_ENTRY / 2.)
            .top(top)
            .size(RAIL_ENTRY)
            .rounded(px(9.))
            .flex()
            .items_center()
            .justify_center()
            .cursor_pointer()
            .bg(lit.opacity(lit.a * crate::widgets::lit("shell-rail-list")))
            .child(hover_layer("shell-rail-list"))
            .managed_tooltip_at(gpui_component::Placement::Right, |window, cx| tip(t("Sidebar"), window, cx))
            .on_click(cx.listener(|this, _, window, cx| {
                crate::widgets::swallow_click(window, cx);
                this.toggle_sidebar(window, cx)
            }))
            .child(Icon::default().path("icons/folder.svg").with_size(px(18.)).text_color(theme.muted_foreground));
        // Its middle on the rail's, as far from the foot as from the sides
        // and a little more.
        let picture = self.picture("rail-picture", gpui_component::Placement::Right, &theme, cx).absolute().left(mid - px(PICTURE / 2.)).bottom(px(18.));
        Some(Self::drag_region(div()).absolute().top_0().left_0().h_full().w(RAIL_W).opacity(shown).child(rule).child(list).child(picture).into_any_element())
    }

    // -- the strip --------------------------------------------------------------

    /// The strip's two buttons, drawn once over the window and never in the
    /// sidebar or the rail: beside the traffic lights on the sidebar's title
    /// row while the sidebar is there, and at the rail's head, a size larger,
    /// while it is folded. Between the two each slides on a line, on the
    /// sidebar's own clock, as the lights do (`sys::fold_lights`).
    fn render_strip(&self, cx: &mut Context<Self>) -> impl IntoElement {
        let k = self.side_t();
        let theme = self.frame_theme(cx);
        let size = STRIP_BTN + (RAIL_ENTRY - STRIP_BTN) * (1. - k);
        let icon_size = px(16. + 2. * (1. - k));
        let folded = k < 0.5;
        let left = if cfg!(target_os = "macos") { TRAFFIC_W + px(2.) } else { px(10.) };
        let row = px(1.) + FRAME / 2. + (TITLEBAR_H - STRIP_BTN) / 2.;
        let button = |ix: f32, id: &'static str, icon: IconName, label: SharedString| {
            let hover = theme.foreground.opacity(0.07);
            let (x, y) = (left + STRIP_BTN * ix, row);
            let (rx, ry) = (RAIL_W / 2. - RAIL_ENTRY / 2., RAIL_TOP + (RAIL_ENTRY + RAIL_GAP) * ix);
            div()
                .id(id)
                .absolute()
                .left(rx + (x - rx) * k)
                .top(ry + (y - ry) * k)
                .size(size)
                .rounded(px(6. + 2. * (1. - k)))
                .flex()
                .items_center()
                .justify_center()
                .cursor_pointer()
                .bg(hover.opacity(hover.a * lit(&format!("shell-strip-{id}"))))
                .child(hover_layer(format!("shell-strip-{id}")))
                .map(|d| if folded { d.managed_tooltip_at(gpui_component::Placement::Right, move |window, cx| tip(label.clone(), window, cx)) } else { d.managed_tooltip(move |window, cx| tip(label.clone(), window, cx)) })
                .child(Icon::new(icon).with_size(icon_size).text_color(theme.muted_foreground))
        };
        // A newer version waiting: a dot on the gear, seen with the settings
        // shut, as About's in the rail is with them open.
        let waiting = self.update.found.is_some();
        let gear_dot = self.motion.amount("gear-dot", waiting, cx);
        div()
            .absolute()
            .top_0()
            .left_0()
            .child(button(0., "strip-sidebar", IconName::PanelLeft, t("Sidebar (⌘B)").into()).on_click(cx.listener(|this, _, window, cx| {
                crate::widgets::swallow_click(window, cx);
                this.toggle_sidebar(window, cx)
            })))
            .child(button(1., "strip-settings", IconName::Settings, t("Settings (⌘,)").into()).children(crate::widgets::waiting_dot(waiting, gear_dot, theme.primary)).on_click(cx.listener(|this, _, window, cx| {
                crate::widgets::swallow_click(window, cx);
                this.open_settings(None, window, cx)
            })))
    }

    /// The window's top is the app's to drag by, and a button on it takes
    /// its press first (`on_click` above stops it).
    fn drag_region(el: Div) -> Div {
        el.on_mouse_down(MouseButton::Left, |ev, window, _| {
            if ev.click_count == 2 {
                window.titlebar_double_click();
            }
        })
        .on_mouse_move(|ev, window, _| {
            if ev.pressed_button == Some(MouseButton::Left) {
                window.start_window_move();
            }
        })
    }

    // -- the page ---------------------------------------------------------------

    fn section(title: SharedString, body: impl IntoElement, theme: &gpui_component::Theme) -> Div {
        v_flex().gap(px(10.)).child(div().text_size(px(12.)).font_weight(FontWeight::SEMIBOLD).text_color(theme.muted_foreground).child(title)).child(body)
    }

    /// A fold: the box's height runs up from nothing and back, the content
    /// fading with it. The content keeps its own height, cut by the box,
    /// and says how tall it is as it is drawn. The first sight plays
    /// nothing.
    fn render_fold(&self, cx: &mut Context<Self>) -> Option<AnyElement> {
        let theme = cx.theme().clone();
        let moving = self.motion.amount("fold", self.fold_open, cx);
        if !self.fold_open && moving.is_none() {
            return None;
        }
        let measured = self.fold_h.clone();
        let entity = cx.entity().downgrade();
        let content = v_flex()
            .relative()
            .flex_shrink_0()
            // The room between the fold and its head is inside the fold,
            // so it goes with the box.
            .pt(px(10.))
            .gap(px(6.))
            .text_size(px(13.))
            .text_color(theme.muted_foreground)
            .child(t("A fold opens under its row and closes back to it."))
            .child(t("What is around it slides, and nothing jumps."))
            .child(
                canvas(
                    move |b, _, cx| {
                        let h = f32::from(b.size.height);
                        if (measured.get() - h).abs() > 0.5 {
                            measured.set(h);
                            let _ = entity.update(cx, |_, cx| cx.notify());
                        }
                    },
                    |_, _, _, _| {},
                )
                .absolute()
                .inset_0(),
            );
        let tall = self.fold_h.clone();
        // The box has no id, moving or at rest, so what is in it keeps its
        // own ids when the motion starts and ends (`docs/design.md`, A
        // motion keeps no id).
        let wrap = v_flex().overflow_hidden().child(content);
        Some(match moving {
            Some(at) => wrap.h(px(tall.get() * at)).opacity(at).child(crate::widgets::next_frame()).into_any_element(),
            None => wrap.into_any_element(),
        })
    }

    /// A mark at work: it turns on the window's clock, made again by itself
    /// about 30 times a second while it does, the window left as it is.
    fn render_working(&self, cx: &App) -> AnyElement {
        let theme = cx.theme();
        // One width at work and at rest, so Start's press moves nothing.
        if !self.working {
            return div().w(WORKING_W).h(px(16.)).into_any_element();
        }
        let ink = theme.link;
        ambient::live(move |_, _| {
            let turn = ambient::phase(TURN);
            let breath = ambient::pulse(0.35, 1., ambient::phase(TURN * 2));
            h_flex()
                .w(WORKING_W)
                .gap(px(8.))
                .items_center()
                .child(Icon::default().path("icons/loader-circle.svg").with_size(px(16.)).text_color(ink).rotate(percentage(turn)))
                .child(div().size(px(7.)).rounded_full().bg(ink).opacity(breath))
        })
        .into_any_element()
    }

    fn render_page(&mut self, window: &mut Window, cx: &mut Context<Self>) -> AnyElement {
        let theme = cx.theme().clone();
        let buttons = h_flex()
            .gap(px(8.))
            .flex_wrap()
            .child(div().id("tip-copy").managed_tooltip(|window, cx| tip(t("Copy (⌘C)"), window, cx)).child(choice_pill("copy", "icons/copy.svg", t("Copy"), Press::Quiet, false, &theme)))
            .child(choice_pill("save", "icons/check.svg", t("Save"), Press::Primary, false, &theme))
            .child(choice_pill("delete", "icons/trash.svg", t("Delete"), Press::Danger, false, &theme))
            .child(choice_pill("later", "icons/history.svg", t("Not now"), Press::Quiet, true, &theme));
        let choose = self.motion.segmented(
            "range",
            vec![("day", "icons/sun.svg", t("Day").into()), ("week", "icons/calendar.svg", t("Week").into()), ("month", "icons/layout-dashboard.svg", t("Month").into())],
            self.choice,
            false,
            Rc::new(|this: &mut Self, key, _, cx| {
                this.choice = key;
                cx.notify();
            }),
            cx,
        );
        let switch = self.motion.switch(
            "sample",
            self.cfg.app.sample_switch,
            Rc::new(|this: &mut Self, on, _, cx| {
                this.cfg.app.sample_switch = on;
                let _ = Config::edit(|c| c.app.sample_switch = on);
                cx.notify();
            }),
            cx,
        );
        let fold_head = h_flex()
            .id("fold-head")
            .gap(px(6.))
            .items_center()
            .cursor_pointer()
            .text_size(px(13.))
            .on_click(cx.listener(|this, _, _, cx| {
                this.fold_open = !this.fold_open;
                cx.notify();
            }))
            .child(Icon::default().path(if self.fold_open { "icons/chevron-down.svg" } else { "icons/chevron-right.svg" }).with_size(px(14.)).text_color(theme.muted_foreground))
            .child(t("Details"));
        let working = h_flex()
            .gap(px(10.))
            .items_center()
            .child(small_pill("work", if self.working { "icons/pause.svg" } else { "icons/play.svg" }, if self.working { t("Stop") } else { t("Start") }, Press::Quiet, false, &theme).w(WORK_W).justify_center().on_click(cx.listener(|this, _, _, cx| {
                this.working = !this.working;
                cx.notify();
            })))
            .child(self.render_working(cx));
        self.scrollers.name(&self.box_scroll);
        let rows = (0..40).map(|i| {
            let lit = self.pressed_row == Some(i);
            h_flex()
                .id(("box-row", i as usize))
                .h(px(30.))
                .px(px(12.))
                .items_center()
                .text_size(px(13.))
                .when(i > 0, |d| d.border_t_1().border_color(theme.border))
                .when(lit, |d| d.bg(theme.foreground.opacity(0.05)))
                .on_mouse_down(
                    MouseButton::Right,
                    cx.listener(move |this, ev: &MouseDownEvent, window, cx| {
                        crate::widgets::swallow_click(window, cx);
                        this.pressed_row = Some(i);
                        let reveal = crate::sys::REVEAL_LABEL;
                        this.menus.show(
                            "row",
                            ev.position,
                            vec![
                                Entry::choice("open", "icons/external-link.svg", t("Open")),
                                Entry::choice("reveal", "icons/folder.svg", t(reveal)),
                                Entry::Rule,
                                Entry::choice("copy", "icons/copy.svg", t("Copy Name")),
                                Entry::Rule,
                                Entry::choice("rename", "icons/pencil-simple.svg", t("Rename…")),
                                Entry::choice("delete", "icons/trash.svg", t("Delete")),
                            ],
                        );
                        cx.notify();
                    }),
                )
                .child(tf("Row {n}", &[("n", &(i + 1))]))
        });
        let scroll_box = div()
            .relative()
            .h(px(180.))
            .rounded(px(12.))
            .border_1()
            .border_color(theme.border)
            .overflow_hidden()
            .child(v_flex().id("box").size_full().overflow_y_scroll().track_scroll(&self.box_scroll).children(rows))
            .vertical_scrollbar(&self.box_scroll)
            // A row's ground and its line reach the corners as it scrolls.
            .child(round_corners(px(11.), theme.background));
        let _ = window;
        v_flex()
            .w(CONTENT_W)
            .max_w_full()
            .mx_auto()
            .py(px(28.))
            .px(px(24.))
            .gap(px(28.))
            .child(div().text_size(px(24.)).font_weight(FontWeight::SEMIBOLD).child(t("The standard, drawn")))
            .child(Self::section(t("Buttons").into(), buttons, &theme))
            .child(Self::section(t("A choice among a few").into(), h_flex().child(choose), &theme))
            .child(Self::section(t("On or off").into(), h_flex().gap(px(12.)).items_center().child(switch).child(div().text_size(px(13.)).child(t("A switch"))), &theme))
            .child(Self::section(t("A fold").into(), v_flex().child(fold_head).children(self.render_fold(cx)), &theme))
            .child(Self::section(t("At work").into(), working, &theme))
            .child(Self::section(count(40, "{n} row in a box", "{n} rows in a box").into(), scroll_box, &theme))
            .into_any_element()
    }

    // -- the settings and updates ------------------------------------------------

    /// The settings, at the section asked for: the first when none is, since each visit is for something else, or the one showing while the window is open.
    pub fn open_settings(&mut self, section: Option<&'static str>, _window: &mut Window, cx: &mut Context<Self>) {
        let open = self.settings.is_some_and(|h| cx.windows().iter().any(|w| w.window_id() == h.window_id()));
        let section = section.or((!open).then_some(crate::settings::SECTIONS[0].0));
        if let Some(s) = section.filter(|s| *s != self.settings_section) {
            self.settings_section = s;
            self.settings_scroll.set_offset(point(px(0.), px(0.)));
        }
        // After this update: opening reads the view this call is inside.
        let weak = cx.entity().downgrade();
        cx.defer(move |cx| crate::settings::open(weak, cx));
        cx.notify();
    }

    fn check_updates_later(&self, cx: &mut Context<Self>) {
        if update::from_store() {
            return;
        }
        let state = update::UpdateState::load();
        let now = std::time::SystemTime::now().duration_since(std::time::UNIX_EPOCH).map(|d| d.as_secs_f64()).unwrap_or(0.);
        if now - state.last_check < 86_400. {
            return;
        }
        cx.spawn(async move |this, cx| {
            let _ = this.update(cx, |this, cx| this.check_updates(false, cx));
        })
        .detach();
    }

    /// Ask for the newest version, off the main thread. What a check the
    /// person `asked` for found is said beside the row's name; the daily
    /// one says only that a version waits, or that GitHub could not be
    /// reached.
    pub(crate) fn check_updates(&mut self, asked: bool, cx: &mut Context<Self>) {
        self.update.checking = true;
        self.update.outcome = None;
        self.update.said.set(Said::New);
        cx.notify();
        let task = cx.background_executor().spawn(async { update::latest() });
        cx.spawn(async move |this, cx| {
            let found = task.await;
            let _ = this.update(cx, |this, cx| {
                this.update.checking = false;
                match found {
                    Ok(latest) => {
                        let now = std::time::SystemTime::now().duration_since(std::time::UNIX_EPOCH).map(|d| d.as_secs_f64()).unwrap_or(0.);
                        let _ = update::UpdateState { last_check: now, latest: latest.clone() }.save();
                        if update::is_newer(&latest, update::current_version()) {
                            this.update.found = Some(latest);
                        } else {
                            this.update.found = None;
                            this.update.outcome = asked.then_some(Outcome::UpToDate);
                        }
                    }
                    Err(e) => this.update.outcome = Some(Outcome::CheckFailed(tf("The check did not go through: {why}", &[("why", &e)]))),
                }
                this.update.said.set(Said::New);
                cx.notify();
            });
        })
        .detach();
    }

    /// Fetch the newest version and put it in place, then quit: the new
    /// app opens once this one has gone.
    pub(crate) fn install_update(&mut self, cx: &mut Context<Self>) {
        let Some(version) = self.update.found.clone() else { return };
        self.update.installing = true;
        self.update.progress = Some(0);
        self.update.outcome = None;
        self.update.said.set(Said::New);
        cx.notify();
        // How far the download is, and none once it is being put in place.
        let (tx, rx) = std::sync::mpsc::channel::<Option<u32>>();
        let task = cx.background_executor().spawn(async move {
            let file = update::download(&version, &|done, total| {
                if let Some(total) = total.filter(|t| *t > 0) {
                    let _ = tx.send(Some((done * 100 / total) as u32));
                }
            })?;
            let _ = tx.send(None);
            update::install(&file)
        });
        cx.spawn(async move |this, cx| {
            let ticker = async {
                loop {
                    cx.background_executor().timer(Duration::from_millis(200)).await;
                    let p = rx.try_iter().last();
                    if this.update(cx, |this, cx| {
                        if let Some(p) = p.filter(|p| *p != this.update.progress) {
                            this.update.progress = p;
                            cx.notify();
                        }
                    }).is_err() {
                        break;
                    }
                }
            };
            let done = futures_lite_select(task, ticker).await;
            let _ = this.update(cx, |this, cx| {
                this.update.installing = false;
                this.update.progress = None;
                match done {
                    Ok(()) => cx.quit(),
                    Err(e) => this.update.outcome = Some(Outcome::InstallFailed(tf("The update did not go through: {e}", &[("e", &e)]))),
                }
                this.update.said.set(Said::New);
                cx.notify();
            });
        })
        .detach();
    }
}

/// A fade at a scroller's top or foot, there while there is more that way.
/// It comes and goes with the scroll, which draws the view at each step.
fn edge_fade(handle: &ScrollHandle, ground: Hsla, top: bool) -> Option<AnyElement> {
    let (at, most) = (-handle.offset().y, handle.max_offset().y);
    let more = if top { at > px(1.) } else { at < most - px(1.) };
    more.then(|| {
        let (from, to) = if top { (ground, ground.opacity(0.)) } else { (ground.opacity(0.), ground) };
        div()
            .absolute()
            .left_0()
            .right_0()
            .h(px(28.))
            .map(|d| if top { d.top_0() } else { d.bottom_0() })
            // As round as the box it is in: a clip leaves it square.
            .child(
                canvas(
                    |bounds, window, _| window.round_within(bounds),
                    move |bounds, corners, window, _| window.paint_quad(fill(bounds, linear_gradient(180., linear_color_stop(from, 0.), linear_color_stop(to, 1.))).corner_radii(corners)),
                )
                .size_full(),
            )
            .into_any_element()
    })
}

/// The first of a task and a loop that never ends: the task's answer.
async fn futures_lite_select<T: 'static>(task: Task<T>, ticker: impl std::future::Future<Output = ()>) -> T {
    use std::future::Future as _;
    use std::pin::pin;
    let mut task = pin!(task);
    let mut ticker = pin!(ticker);
    std::future::poll_fn(move |cx| {
        if let std::task::Poll::Ready(v) = task.as_mut().poll(cx) {
            return std::task::Poll::Ready(v);
        }
        let _ = ticker.as_mut().poll(cx);
        std::task::Poll::Pending
    })
    .await
}

impl Render for Shell {
    fn render(&mut self, window: &mut Window, cx: &mut Context<Self>) -> impl IntoElement {
        crate::widgets::drawing(window, cx);
        self.scrollers.begin();
        let theme = cx.theme().clone();
        let frame = theme.title_bar;
        if self.ground.get() != Some(frame) {
            self.ground.set(Some(frame));
            crate::sys::set_window_ground(window, frame.to_rgb());
        }
        if self.sidebar_moving() {
            window.request_animation_frame();
        }
        let t_side = self.side_t();
        let side_w = (SIDEBAR_W * t_side).round();
        // The lights go between their row and the rail's head on the same
        // clock, and the sidebar fades in over the last part of the way.
        crate::sys::fold_lights(window, t_side, f32::from(RAIL_W / 2.));
        let side_shown = ((t_side - 0.375) / 0.625).clamp(0., 1.);
        self.scrollers.name(&self.page_scroll);
        let page = self.render_page(window, cx);
        // The strip and its two ends are there on every page. The sample's
        // left button shows the sidebar's list and puts it away; the right
        // one has nothing to act on, so it is pale.
        let left = self.motion.strip_button(
            "strip-list",
            "icons/list-details.svg",
            t("List"),
            self.listed,
            true,
            |this: &mut Self, _, cx| {
                this.listed = !this.listed;
                cx.notify();
            },
            cx,
        );
        let right = self.motion.strip_button("strip-details", "icons/info.svg", t("Details"), false, false, |_: &mut Self, _, _| {}, cx);
        let card = v_flex()
            .flex_1()
            .min_w_0()
            .h_full()
            .rounded(CARD_R)
            .bg(theme.background)
            .text_color(theme.foreground)
            .overflow_hidden()
            .child(Self::drag_region(h_flex().h(TITLEBAR_H - FRAME).flex_shrink_0().px(px(8.)).items_center()).child(left).child(div().flex_1()).child(right))
            .child(
                div()
                    .relative()
                    .flex_1()
                    .min_h_0()
                    .child(div().id("page").size_full().overflow_y_scroll().track_scroll(&self.page_scroll).child(page_in("page", div().child(page))))
                    .children(edge_fade(&self.page_scroll, theme.background, true))
                    .children(edge_fade(&self.page_scroll, theme.background, false))
                    .vertical_scrollbar(&self.page_scroll),
            )
            // The bottom fade and the page under it reach the card's
            // corners; the frame is laid back over their outsides.
            .child(round_corners(CARD_R, frame));
        let pick = Rc::new(|this: &mut Self, what: &'static str, id: SharedString, window: &mut Window, cx: &mut Context<Self>| this.menu_pick(what, id, window, cx));
        let close = Rc::new(|this: &mut Self, cx: &mut Context<Self>| {
            this.pressed_row = None;
            this.menus.close(cx);
            cx.notify();
        });
        let menu = if self.menus.drawn().is_some_and(|m| m.what == "row") { self.menus.render(pick, close, cx) } else { None };
        // Nothing scrolls under a menu.
        if menu.is_some() {
            self.scrollers.over();
        }
        let ambient = self.ambient.clone();
        div()
            .id("shell")
            .key_context(KEY_CONTEXT)
            .track_focus(&self.focus)
            .size_full()
            .relative()
            .bg(frame)
            .on_action(cx.listener(|this, _: &ToggleSidebar, window, cx| this.toggle_sidebar(window, cx)))
            .on_action(cx.listener(|this, _: &Escape, _, cx| {
                this.pressed_row = None;
                this.menus.close(cx);
                cx.notify();
            }))
            .child(crate::scroll::router(&self.scrollers, cx.entity_id()))
            // The clock's step, asked for at the end of the frame.
            .child(canvas(|_, _, _| (), move |_, _, window, cx| ambient::after_frame(&ambient, window, cx)).absolute().size_0())
            // The sidebar's room in the row grows from nothing to its width
            // while the sidebar stays where it stands in it, and the card's
            // left edge waits at the rail's until that room is past it.
            .child(
                h_flex()
                    .size_full()
                    .items_stretch()
                    .when(t_side > 0., |d| d.child(div().h_full().flex_shrink_0().w(side_w).overflow_hidden().child(div().h_full().w(SIDEBAR_W).opacity(side_shown).child(self.render_sidebar(cx)))))
                    .child(div().flex_1().min_w_0().h_full().pt(FRAME).pb(FRAME).pr(FRAME).pl((RAIL_W - side_w).max(px(0.))).child(card)),
            )
            .children(self.render_rail(cx))
            .child(self.render_strip(cx))
            .children(crate::csd::chrome(window, px(1.) + FRAME / 2. + TITLEBAR_H / 2. - px(12.), |window, _| window.remove_window(), cx))
            .children(menu)
            .child(self.ambient.clone())
    }
}

impl Shell {
    fn menu_pick(&mut self, what: &'static str, id: SharedString, window: &mut Window, cx: &mut Context<Self>) {
        if what == "row" && id.as_ref() == "reveal" {
            crate::sys::reveal(&starter_core::paths::config_file());
        }
        let _ = window;
        self.pressed_row = None;
        self.menus.close(cx);
        cx.notify();
    }

    /// The window a script's picture is of when it is not the main one: the
    /// file browser's while it asks, else the settings'.
    fn in_front(&self, cx: &App) -> Option<AnyWindowHandle> {
        file_browser::browser(cx).and_then(|b| b.read(cx).window()).or(self.settings)
    }

    /// For a script: a picture of the window once it is drawn, or after
    /// `STARTER_SHOT_WAIT` milliseconds (a note gone), then quit. The one in
    /// front (`in_front`), else the main one.
    pub fn shoot_later(&self, path: std::path::PathBuf, window: &mut Window, cx: &mut Context<Self>) {
        let wait = std::env::var("STARTER_SHOT_WAIT").ok().and_then(|w| w.parse::<u64>().ok()).unwrap_or(900);
        cx.spawn_in(window, async move |this, cx| {
            cx.background_executor().timer(Duration::from_millis(wait)).await;
            let front = this.update(cx, |s, cx| s.in_front(cx)).ok().flatten();
            let _ = cx.update(|window, cx| {
                let shot = match front {
                    Some(h) => h.update(cx, |_, w, _| crate::sys::shoot_window(w, &path)).unwrap_or_else(|e| Err(e.to_string())),
                    None => crate::sys::shoot_window(window, &path),
                };
                if let Err(e) = shot {
                    eprintln!("starter: STARTER_SHOT: {e}");
                }
                cx.quit();
            });
        })
        .detach();
    }

    /// For a script: a fold opened, the sidebar folded, or the settings
    /// shown, by name (`STARTER_GO=fold;sidebar;settings`), or the sidebar held part way
    /// out (`sidebar=0.5`). `wait=300` gives the window that long before the
    /// next, and `shot=<path>` is a picture there and then with the window
    /// left open: a motion looked at part way.
    pub fn go(&mut self, steps: &str, window: &mut Window, cx: &mut Context<Self>) {
        let steps: Vec<String> = steps.split(';').map(str::to_string).collect();
        cx.spawn_in(window, async move |this, cx| {
            for step in steps {
                if let Some(ms) = step.strip_prefix("wait=") {
                    cx.background_executor().timer(Duration::from_millis(ms.parse().unwrap_or(200))).await;
                } else if let Some(path) = step.strip_prefix("shot=") {
                    let front = this.update(cx, |s, cx| s.in_front(cx)).ok().flatten();
                    let path = std::path::PathBuf::from(path);
                    let _ = cx.update(|window, cx| {
                        let shot = match front {
                            Some(h) => h.update(cx, |_, w, _| crate::sys::shoot_window(w, &path)).unwrap_or_else(|e| Err(e.to_string())),
                            None => crate::sys::shoot_window(window, &path),
                        };
                        if let Err(e) = shot {
                            eprintln!("starter: STARTER_GO: shot: {e}");
                        }
                    });
                } else if this.update_in(cx, |this, window, cx| this.step(&step, window, cx)).is_err() {
                    return;
                }
            }
        })
        .detach();
    }

    fn step(&mut self, step: &str, window: &mut Window, cx: &mut Context<Self>) {
        match step {
            "fold" => self.fold_open = true,
            "sidebar" => self.toggle_sidebar(window, cx),
            s if s.starts_with("sidebar=") => self.side_held = s["sidebar=".len()..].parse().ok(),
            "work" => self.working = true,
            "empty" => self.listed = false,
            // The person's picture: asked for in the file browser, or that
            // file, which goes the way a chosen one does; `picture=` alone
            // takes it away.
            "picture" => self.pick_picture(cx),
            s if s.starts_with("picture=") => self.use_picture(Some(&s["picture=".len()..]).filter(|p| !p.is_empty()).map(Into::into), cx),
            // A newer version waits, as a check finding one says: the
            // gear's and About's dots, the button and the link to its
            // notes. Nothing is fetched.
            "updatefound" => self.update.found = Some("9.9.9".into()),
            // The Updates button's own press: a real check, fetched.
            "check" => self.check_updates(true, cx),
            // Each state the Updates row comes to after a press;
            // nothing is fetched.
            "checking" => self.update.checking = true,
            "uptodate" => self.update.outcome = Some(Outcome::UpToDate),
            "checkfailed" => self.update.outcome = Some(Outcome::CheckFailed(tf("The check did not go through: {why}", &[("why", &"GitHub answered 404")]))),
            "downloading" | "installing" => {
                self.update.found = Some("9.9.9".into());
                self.update.installing = true;
                self.update.progress = (step == "downloading").then_some(100);
            }
            "installfailed" => {
                self.update.found = Some("9.9.9".into());
                self.update.outcome = Some(Outcome::InstallFailed(tf("The update did not go through: {e}", &[("e", &"the disk image could not be opened")])));
            }
            "menu" => {
                self.pressed_row = Some(2);
                self.menus.show("row", point(px(420.), px(560.)), vec![Entry::choice("open", "icons/external-link.svg", t("Open")), Entry::Rule, Entry::choice("copy", "icons/copy.svg", t("Copy Name")), Entry::choice("delete", "icons/trash.svg", t("Delete"))]);
            }
            // The settings, or with none open the window, that wide and that
            // tall, as a hand on its edge makes it: `size=900,600`.
            s if s.starts_with("size=") => {
                let mut n = s["size=".len()..].split(',').filter_map(|n| n.parse().ok()).map(px);
                if let (Some(w), Some(h)) = (n.next(), n.next()) {
                    match self.settings {
                        Some(settings) => cx.defer(move |cx| drop(settings.update(cx, |_, window, _| window.resize(size(w, h))))),
                        None => window.resize(size(w, h)),
                    }
                }
            }
            // The language's list, dropped from its pill in the settings.
            "languages" => self.drop_languages(cx),
            _ => {}
        }
        cx.notify();
    }
}

impl Focusable for Shell {
    fn focus_handle(&self, _: &App) -> FocusHandle {
        self.focus.clone()
    }
}
