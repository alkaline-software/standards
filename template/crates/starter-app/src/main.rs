// A release build on Windows has no console window beside it.
#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

mod ambient;
mod assets;
mod avatar;
mod browser;
mod csd;
mod empty;
#[allow(dead_code)]
mod fonts;
mod i18n;
mod licenses;
mod look;
mod menu;
#[allow(dead_code)] // zooming and what scrolls by itself, for a product that has them
mod scroll;
mod settings;
mod shell;
mod sys;
mod ui_state;
mod widgets;

use gpui::*;
use gpui_component::Root;

use i18n::t;
use shell::{Escape, OpenSettings, Shell, ToggleSidebar, KEY_CONTEXT, MIN_W};
use starter_core::config::Config;

actions!(starter_app, [Quit, CloseWindow, Hide, HideOthers, ShowAll, Minimize, Zoom, ToggleFullScreen]);

/// A shortcut is named as the Mac has it and bound as `secondary-<key>`,
/// which gpui makes ⌘ on a Mac and Ctrl elsewhere.
fn key_bindings() -> Vec<KeyBinding> {
    let mut keys = vec![
        KeyBinding::new("secondary-b", ToggleSidebar, Some(KEY_CONTEXT)),
        KeyBinding::new("escape", Escape, Some(KEY_CONTEXT)),
        KeyBinding::new("escape", Escape, Some(settings::SETTINGS_CONTEXT)),
        KeyBinding::new("secondary-,", OpenSettings, None),
        KeyBinding::new("secondary-w", CloseWindow, None),
        KeyBinding::new("secondary-q", Quit, None),
    ];
    if cfg!(target_os = "macos") {
        keys.extend([KeyBinding::new("secondary-h", Hide, None), KeyBinding::new("secondary-alt-h", HideOthers, None), KeyBinding::new("secondary-m", Minimize, None), KeyBinding::new("ctrl-secondary-f", ToggleFullScreen, None)]);
    }
    keys
}

/// The menus, made again when the window's language changes.
pub(crate) fn app_menus() -> Vec<Menu> {
    let mac = cfg!(target_os = "macos");
    let mut app_items = vec![MenuItem::action(t("Settings…"), OpenSettings), MenuItem::separator()];
    if mac {
        app_items.extend([MenuItem::action(t("Hide Starter"), Hide), MenuItem::action(t("Hide Others"), HideOthers), MenuItem::action(t("Show All"), ShowAll), MenuItem::separator()]);
    }
    app_items.push(MenuItem::action(t("Quit Starter"), Quit));
    let mut menus = vec![Menu { name: "Starter".into(), items: app_items, disabled: false }, Menu { name: t("File").into(), disabled: false, items: vec![MenuItem::action(t("Close Window"), CloseWindow)] }];
    if mac {
        menus.push(Menu {
            name: t("Edit").into(),
            disabled: false,
            items: vec![
                MenuItem::os_action(t("Undo"), gpui_component::input::Undo, OsAction::Undo),
                MenuItem::os_action(t("Redo"), gpui_component::input::Redo, OsAction::Redo),
                MenuItem::separator(),
                MenuItem::os_action(t("Cut"), gpui_component::input::Cut, OsAction::Cut),
                MenuItem::os_action(t("Copy"), gpui_component::input::Copy, OsAction::Copy),
                MenuItem::os_action(t("Paste"), gpui_component::input::Paste, OsAction::Paste),
                MenuItem::os_action(t("Select All"), gpui_component::input::SelectAll, OsAction::SelectAll),
            ],
        });
    }
    menus.push(Menu { name: t("View").into(), disabled: false, items: vec![MenuItem::action(t("Toggle Sidebar"), ToggleSidebar)] });
    menus.push(Menu { name: t("Window").into(), disabled: false, items: vec![MenuItem::action(t("Minimize"), Minimize), MenuItem::action(t("Zoom"), Zoom), MenuItem::action(t("Toggle Full Screen"), ToggleFullScreen)] });
    menus
}

/// The main window's view, for an action that reaches no view.
struct MainShell(WeakEntity<Shell>, AnyWindowHandle);

impl Global for MainShell {}

fn with_active_window(cx: &mut App, f: impl FnOnce(&mut Window) + 'static) {
    let Some(w) = cx.active_window() else { return };
    cx.defer(move |cx| {
        w.update(cx, |_, window, _| f(window)).ok();
    });
}

/// The remembered bounds, when their center is still on a screen, with an
/// edge within two points of the screen's usable area taken to it: a
/// window a point short of the screen showed the window behind it there.
fn remembered_bounds(cx: &App) -> Option<Bounds<Pixels>> {
    let r = ui_state::UiState::load().window?;
    let b = Bounds { origin: point(px(r.x), px(r.y)), size: size(px(r.w).max(MIN_W), px(r.h.max(480.))) };
    let center = point(b.origin.x + b.size.width / 2., b.origin.y + b.size.height / 2.);
    let display = cx.displays().into_iter().find(|d| d.bounds().contains(&center))?;
    let area = display.visible_bounds();
    let near = |a: Pixels, to: Pixels| a != to && (a - to).abs() <= px(2.);
    let (mut l, mut tp, mut r2, mut bt) = (b.left(), b.top(), b.right(), b.bottom());
    if near(l, area.left()) {
        l = area.left();
    }
    if near(tp, area.top()) {
        tp = area.top();
    }
    if near(r2, area.right()) {
        r2 = area.right();
    }
    if near(bt, area.bottom()) {
        bt = area.bottom();
    }
    Some(Bounds::from_corners(point(l, tp), point(r2, bt)))
}

fn open_main_window(cx: &mut App) -> anyhow::Result<WindowHandle<Root>> {
    let bounds = remembered_bounds(cx).unwrap_or_else(|| Bounds::centered(None, size(px(1080.), px(720.)), cx));
    let titlebar = if cfg!(target_os = "macos") {
        TitlebarOptions { title: None, appears_transparent: true, traffic_light_position: Some(point(px(sys::LIGHTS_ROW.0), px(sys::LIGHTS_ROW.1))) }
    } else {
        TitlebarOptions { title: Some("Starter".into()), appears_transparent: false, traffic_light_position: None }
    };
    cx.open_window_sync(
        WindowOptions {
            window_bounds: Some(WindowBounds::Windowed(bounds)),
            titlebar: Some(titlebar),
            window_min_size: Some(size(MIN_W, px(480.))),
            // The desktop file's name, or a Linux shell shows a blank icon.
            app_id: Some("Starter".into()),
            app_owns_titlebar_drag: true,
            ..Default::default()
        },
        |window, cx| {
            window
                .observe_window_appearance(|window, cx| {
                    let appearance = Config::load().app.appearance;
                    look::apply(&appearance, Some(window), cx);
                })
                .detach();
            look::apply(&Config::load().app.appearance, Some(window), cx);
            let shell = cx.new(|cx| Shell::new(window, cx));
            let focus = shell.read(cx).focus_handle().clone();
            window.focus(&focus, cx);
            // What the window remembers is written as its close button
            // closes it: on Windows and Linux that ends the app with no
            // quit to save at.
            let asked = shell.downgrade();
            window.on_window_should_close(cx, move |window, cx| {
                let _ = asked.update(cx, |s, _| s.save_ui(window));
                // On a Mac the app goes on, and its write with it.
                if !cfg!(target_os = "macos") {
                    ui_state::finish();
                }
                true
            });
            cx.set_global(MainShell(shell.downgrade(), window.window_handle()));
            // For a script: steps, a section of the settings, a picture.
            let go = std::env::var("STARTER_GO").ok();
            let section = std::env::var("STARTER_SETTINGS").ok();
            let shot = std::env::var_os("STARTER_SHOT").filter(|p| !p.is_empty());
            shell.update(cx, |s, cx| {
                if let Some(steps) = go.as_deref() {
                    sys::keep_on_top(window);
                    s.go(steps, window, cx);
                }
                if let Some(section) = section.as_deref() {
                    s.open_settings(Some(settings::section_named(section)), window, cx);
                }
                if let Some(path) = shot {
                    s.shoot_later(path.into(), window, cx);
                }
            });
            cx.new(|cx| Root::new(shell, window, cx))
        },
    )
}

fn main() {
    // Velopack's installer runs the app with a hook to answer before
    // anything else.
    #[cfg(windows)]
    velopack::VelopackApp::build().run();
    // A run a script drives leaves the person's clipboard alone.
    if std::env::var_os("STARTER_GO").is_some() {
        // SAFETY: nothing else has been started that reads the environment.
        unsafe { std::env::set_var("GPUI_OWN_PASTEBOARD", "1") };
    }
    let app = gpui_platform::application().with_assets(assets::Assets);
    // The app stays running with no window; a Dock click opens one.
    app.on_reopen(|cx| {
        let main = cx.try_global::<MainShell>().map(|m| m.1);
        if !main.is_some_and(|h| cx.windows().contains(&h)) {
            if let Err(e) = open_main_window(cx) {
                eprintln!("starter: could not open a window: {e}");
            }
        }
        cx.activate(true);
    });
    cursors::install();
    app.run(move |cx: &mut App| {
        gpui_component::init(cx);
        gpui_component::tooltip::set_label(|text, window, cx| widgets::tip(text, window, cx));
        sys::install_dock_icon();
        sys::hover_only_in_sight();
        let cfg = Config::load();
        i18n::set(&i18n::chosen(&cfg.app.language));
        fonts::install(cx);
        look::install(&cfg.app.accent, cx);
        look::apply(&cfg.app.appearance, None, cx);

        cx.on_action(|_: &Quit, cx| cx.quit());
        cx.on_action(|_: &CloseWindow, cx| with_active_window(cx, |w| w.remove_window()));
        cx.on_action(|_: &Minimize, cx| with_active_window(cx, |w| w.minimize_window()));
        cx.on_action(|_: &Zoom, cx| with_active_window(cx, |w| w.zoom_window()));
        cx.on_action(|_: &ToggleFullScreen, cx| with_active_window(cx, |w| w.toggle_fullscreen()));
        cx.on_action(|_: &Hide, cx| cx.hide());
        cx.on_action(|_: &HideOthers, cx| cx.hide_other_apps());
        cx.on_action(|_: &ShowAll, cx| cx.unhide_other_apps());
        cx.on_action(|_: &OpenSettings, cx| {
            let Some(shell) = cx.try_global::<MainShell>().map(|m| m.0.clone()) else { return };
            cx.defer(move |cx| settings::open(shell, cx));
        });

        // However the app ends, what its window remembers is on the disk.
        cx.on_app_quit(|_| {
            ui_state::finish();
            async {}
        })
        .detach();

        cx.bind_keys(key_bindings());
        browser::install(cx);
        cx.set_menus(app_menus());

        if let Err(e) = open_main_window(cx) {
            eprintln!("starter: could not open a window: {e}");
            std::process::exit(1);
        }
        cx.activate(true);
    });
}
