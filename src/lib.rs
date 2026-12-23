//! Perpetuity on PengVIn. The campaign is Luau and runs in VISE; this library registers the scripts and
//! tells them which story save is loaded.

use std::ffi::c_void;

use pengvin_mod::config::ConfigId;
use pengvin_mod::{Host, LogLevel, NativeMod, declare_mod};
use vise_bridge::ViseBridgeMod;

unsafe extern "C" {
    fn perpetuity_watch_saves(host: *const pengvin_mod::HostApi) -> bool;
    fn perpetuity_unwatch_saves();
    fn perpetuity_set_bank(on: bool);
    fn perpetuity_set_fade(on: bool);
    fn perpetuity_set_quiet(on: bool);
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

unsafe extern "C" fn on_quiet(_user: usize, _id: ConfigId, value: bool) {
    // SAFETY: only stores two atomics.
    unsafe { perpetuity_set_quiet(value) };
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
        if let Some(id) = config.register_bool(
            "quiet_radar",
            "Contract and objective icons only when close",
            "The question marks of a search area and of a base with open objectives leave the edge of the radar when they are more than 300 m away. A waypoint on one keeps it there. Their dot in the world goes too, after a restart. Raids and targets always stay.",
            false,
            Some(on_quiet),
            0,
        ) {
            // SAFETY: as in `on_quiet`.
            unsafe { perpetuity_set_quiet(config.get_bool(id)) };
        }
        self.bridge.register_bridge();
        Ok(())
    }

    fn shutdown(&self) {
        self.bridge.shutdown_bridge();
        // SAFETY: ends the watch `init` began; nothing if there was none.
        unsafe { perpetuity_unwatch_saves() };
    }
}

declare_mod!(Perpetuity);
