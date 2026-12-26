//! Perpetuity on PengVIn. The campaign is Luau and runs in VISE; this library registers the scripts and
//! tells them which story save is loaded.

use std::ffi::c_void;
use std::sync::Mutex;

use pengvin_mod::config::{Config, ConfigId};
use pengvin_mod::{Host, LogLevel, NativeMod, declare_mod};
use vise_bridge::ViseBridgeMod;

unsafe extern "C" {
    fn perpetuity_watch_saves(host: *const pengvin_mod::HostApi) -> bool;
    fn perpetuity_unwatch_saves();
    fn perpetuity_set_bank(on: bool);
    fn perpetuity_set_fade(on: bool);
    fn perpetuity_set_language(n: u32);
    fn perpetuity_on_language(store: Option<extern "C" fn(u32) -> bool>);
    fn perpetuity_vise_init(host: *const c_void, info: *mut c_void) -> i32;
    fn perpetuity_vise_shutdown(host: *const c_void);
}

unsafe extern "C" fn on_bank(_user: usize, _id: ConfigId, value: bool) {
    // SAFETY: only stores two atomics.
    unsafe { perpetuity_set_bank(value) };
}

unsafe extern "C" fn on_fade(_user: usize, _id: ConfigId, value: bool) {
    // SAFETY: only stores two atomics.
    unsafe { perpetuity_set_fade(value) };
}

unsafe extern "C" fn on_language(_user: usize, _id: ConfigId, value: u32) {
    // SAFETY: only stores two atomics.
    unsafe { perpetuity_set_language(value + 1) };
}

/// The setting behind Options > Language, once it is registered.
static LANGUAGE: Mutex<Option<(Config, ConfigId)>> = Mutex::new(None);

/// Called from C++, so nothing may unwind out of it.
extern "C" fn store_language(n: u32) -> bool {
    std::panic::catch_unwind(|| store(n)).unwrap_or(false)
}

fn store(n: u32) -> bool {
    let setting = *LANGUAGE.lock().unwrap_or_else(|e| e.into_inner());
    match (setting, n.checked_sub(1)) {
        (Some((config, id)), Some(index)) => config.set_choice(id, index),
        _ => false,
    }
}

struct Perpetuity {
    bridge: ViseBridgeMod,
}

impl NativeMod for Perpetuity {
    fn init(host: Host) -> Result<Self, String> {
        // SAFETY: the host table outlives the mod, and `shutdown` ends the watch.
        if !unsafe { perpetuity_watch_saves(host.raw()) } {
            host.log(LogLevel::Error, "Perpetuity needs PengVIn's saves API (mod ABI 1.6); the campaign will not start");
        }
        Ok(Self {
            bridge: ViseBridgeMod::build(
                host,
                "perpetuity",
                Some(perpetuity_vise_init),
                Some(perpetuity_vise_shutdown),
                Some("scripts"),
                None,
            ),
        })
    }

    fn register(&self, host: Host) -> Result<(), String> {
        let config = host.config();
        if let Some(id) = config.register_choice(
            "language",
            "Language",
            "Menus, messages, news and letters of Perpetuity.",
            &["English", "Deutsch", "Francais", "Espanol", "Portugues (Brasil)"],
            0,
            Some(on_language),
            0,
        ) {
            *LANGUAGE.lock().unwrap_or_else(|e| e.into_inner()) = Some((config, id));
            // SAFETY: as in `on_language`.
            unsafe {
                perpetuity_set_language(config.get_choice(id) + 1);
                perpetuity_on_language(Some(store_language));
            }
        }
        if let Some(id) = config.register_bool(
            "bank_payouts",
            "Pay earnings into BuckMe",
            "Pays what your crew and contracts earn into the character's bank account, up to a balance of $2,000,000. Off keeps earnings in the campaign.",
            true,
            Some(on_bank),
            0,
        ) {
            // SAFETY: as in `on_bank`.
            unsafe { perpetuity_set_bank(config.get_bool(id)) };
        }
        if let Some(id) = config.register_bool(
            "fade_site_panel",
            "Hide the base panel after 8 seconds",
            "The panel at the bottom right of a hostile base goes away and comes back when something changes. It stays up during a turf war.",
            true,
            Some(on_fade),
            0,
        ) {
            // SAFETY: as in `on_fade`.
            unsafe { perpetuity_set_fade(config.get_bool(id)) };
        }
        self.bridge.register_bridge();
        Ok(())
    }

    fn shutdown(&self) {
        self.bridge.shutdown_bridge();
        // SAFETY: only stores an atomic.
        unsafe { perpetuity_on_language(None) };
        *LANGUAGE.lock().unwrap_or_else(|e| e.into_inner()) = None;
        // SAFETY: ends the watch `init` began; nothing if there was none.
        unsafe { perpetuity_unwatch_saves() };
    }
}

declare_mod!(Perpetuity);
