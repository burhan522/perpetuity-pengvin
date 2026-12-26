// Perpetuity's native half on PengVIn: tells the script which story save is loaded, and its settings.
#include "slot_tracker.hpp"

#include <pengvin_mod.h>
#include <vise.hpp>

#include <atomic>
#include <chrono>
#include <cstdio>
#include <string_view>

namespace {

constexpr std::string_view query_event = "inperpetuity.slots.query";
constexpr std::string_view current_event = "inperpetuity.slots.current";
constexpr std::string_view saved_event = "inperpetuity.slots.saved";
constexpr std::string_view followed_event = "inperpetuity.slots.followed";
constexpr std::string_view settings_event = "inperpetuity.settings";
constexpr std::string_view language_event = "inperpetuity.language";
constexpr std::string_view story_blob = "Save Game Data";

perpetuity::SlotTracker g_slots;
const pengvin_host_api_t* g_pengvin = nullptr;
std::uint64_t g_watch = 0;
vise::Host g_vise{};
vise_handle_t g_query{};
vise_handle_t g_language_pick{};
vise_handle_t g_followed{};
vise_handle_t g_tick{};
std::atomic<bool> g_bank{true};
std::atomic<bool> g_fade{true};
std::atomic<unsigned> g_language{1}; // 1 is English
std::atomic<bool> g_settings_due{true};
// Writes the setting in PengVIn, as its own menu does. 1 is English.
std::atomic<bool (*)(unsigned)> g_store_language{nullptr};

std::uint64_t now_ms() noexcept
{
    using namespace std::chrono;
    return static_cast<std::uint64_t>(
        duration_cast<milliseconds>(steady_clock::now().time_since_epoch()).count());
}

// Runs on the title's save thread.
void on_read(std::uintptr_t, pengvin_utf8_t container, const pengvin_save_blobs_t* blobs) noexcept
{
    if (!blobs || !blobs->title_touches || !container.data)
        return;
    const pengvin_utf8_t data{reinterpret_cast<const std::uint8_t*>(story_blob.data()), story_blob.size()};
    if (blobs->title_touches(blobs->ctx, data))
        g_slots.loaded({reinterpret_cast<const char*>(container.data), container.len}, now_ms());
}

// The title keeps one playthrough in several containers: autosaves go to one, a save made by hand
// to another. The campaign has to follow into the container that was written last.
void on_write(std::uintptr_t, pengvin_utf8_t container, const pengvin_save_blobs_t* blobs) noexcept
{
    if (!blobs || !blobs->title_touches || !container.data)
        return;
    const pengvin_utf8_t data{reinterpret_cast<const std::uint8_t*>(story_blob.data()), story_blob.size()};
    if (blobs->title_touches(blobs->ctx, data))
        g_slots.writing({reinterpret_cast<const char*>(container.data), container.len});
}

void on_write_done(std::uintptr_t, pengvin_utf8_t container, bool accepted) noexcept
{
    if (container.data)
        g_slots.written({reinterpret_cast<const char*>(container.data), container.len}, accepted);
}

// The launcher changes a setting on its own thread; the script hears of it on the next script tick.
void VISE_CALL on_tick(void*, double) noexcept
{
    perpetuity::SlotTracker::Saved saved;
    if (g_slots.take_saved(saved)) {
        char json[96];
        const int n = std::snprintf(json, sizeof(json), R"({"generation":%u,"load":%u,"slot":"%s"})", saved.generation,
                                    saved.load, saved.slot.data());
        if (g_vise.emit_event(saved_event, {json, static_cast<std::size_t>(n)},
                              VISE_EVENT_EMIT_DEFERRED | VISE_EVENT_EMIT_EXCLUDE_SELF) != VISE_OK)
            g_slots.untake(saved);
    }
    if (!g_settings_due.exchange(false))
        return;
    char json[64];
    const int n = std::snprintf(json, sizeof(json), R"({"bank":%s,"fade":%s,"language":%u})", g_bank.load() ? "true" : "false",
                                g_fade.load() ? "true" : "false", g_language.load());
    if (g_vise.emit_event(settings_event, {json, static_cast<std::size_t>(n)},
                          VISE_EVENT_EMIT_DEFERRED | VISE_EVENT_EMIT_EXCLUDE_SELF) != VISE_OK)
        g_settings_due.store(true);
}

void VISE_CALL on_query(void*, vise_str_view_t, vise_str_view_t payload) noexcept
{
    // The script asks after every load, also after a script reload that lost its settings.
    g_settings_due.store(true);
    const unsigned generation = perpetuity::number(vise::view(payload), "\"generation\"");
    std::array<char, 9> slot{};
    // No answer: the script asks again a second later.
    if (!g_slots.current(now_ms(), generation, slot))
        return;
    char json[64];
    const int n = std::snprintf(json, sizeof(json), R"({"generation":%u,"slot":"%s"})", generation, slot.data());
    if (g_vise.emit_event(current_event, {json, static_cast<std::size_t>(n)},
                          VISE_EVENT_EMIT_DEFERRED | VISE_EVENT_EMIT_EXCLUDE_SELF) != VISE_OK)
        g_vise.log(VISE_LOG_WARN, "Perpetuity: the save slot answer could not be queued");
}

// The script has stored its campaign under the save it was told of.
void VISE_CALL on_followed(void*, vise_str_view_t, vise_str_view_t payload) noexcept
{
    const std::string_view json = vise::view(payload);
    g_slots.followed(perpetuity::slot_name(json), perpetuity::number(json, "\"generation\""),
                     perpetuity::number(json, "\"load\""));
}

// Options > Language in Perpetuity's own menu. The payload is {"pick":n}.
void VISE_CALL on_language_pick(void*, vise_str_view_t, vise_str_view_t payload) noexcept
{
    const std::string_view text = vise::view(payload);
    const auto at = text.find_first_of("12345");
    if (at != std::string_view::npos) {
        const unsigned n = static_cast<unsigned>(text[at] - '0');
        const auto store = g_store_language.load();
        if (store && store(n))
            g_language.store(n);
    }
    // Also after a refusal, so that the menu shows what is set.
    g_settings_due.store(true);
}

} // namespace

extern "C" bool perpetuity_watch_saves(const pengvin_host_api_t* host)
{
    if (!host || !host->saves.watch)
        return false;
    g_pengvin = host;
    pengvin_save_watcher_t watcher{};
    watcher.size = sizeof(watcher);
    watcher.on_read = &on_read;
    watcher.on_write = &on_write;
    watcher.on_write_done = &on_write_done;
    g_watch = host->saves.watch(host->saves.ctx, &watcher, 0);
    return g_watch != 0;
}

extern "C" void perpetuity_unwatch_saves()
{
    if (g_watch && g_pengvin && g_pengvin->saves.unwatch)
        (void)g_pengvin->saves.unwatch(g_pengvin->saves.ctx, g_watch);
    g_watch = 0;
    g_pengvin = nullptr;
}

extern "C" vise_status_t VISE_CALL perpetuity_vise_init(const vise_host_api_v1* host, vise_plugin_info_v1* info)
{
    const vise::Host api(host);
    if (const auto rc = api.check(); rc != VISE_OK)
        return rc;
    if (!api.has_events())
        return VISE_ERR_NOT_SUPPORTED;
    if (const auto rc = vise::fill_info(info, "Perpetuity", "0.5.16", "wShimp"); rc != VISE_OK)
        return rc;
    g_vise = api;
    auto rc = api.subscribe_event(query_event, on_query, nullptr, &g_query);
    if (rc == VISE_OK) {
        rc = api.register_tick(on_tick, nullptr, &g_tick);
        if (rc != VISE_OK)
            api.unsubscribe_event(g_query);
        else if (api.subscribe_event(language_event, on_language_pick, nullptr, &g_language_pick) != VISE_OK)
            g_language_pick = {}; // the language can still be set in PengVIn's menu
        if (rc == VISE_OK && api.subscribe_event(followed_event, on_followed, nullptr, &g_followed) != VISE_OK) {
            g_followed = {};
            api.log(VISE_LOG_WARN, "Perpetuity: a script reload may resume the campaign of the save that was loaded");
        }
    }
    if (rc != VISE_OK) {
        g_query = {};
        g_tick = {};
        g_vise = {};
    }
    return rc;
}

extern "C" void VISE_CALL perpetuity_vise_shutdown(const vise_host_api_v1*)
{
    if (g_vise && vise_handle_valid(g_query))
        g_vise.unsubscribe_event(g_query);
    if (g_vise && vise_handle_valid(g_language_pick))
        g_vise.unsubscribe_event(g_language_pick);
    g_language_pick = {};
    if (g_vise && vise_handle_valid(g_tick))
        g_vise.unregister_tick(g_tick);
    if (g_vise && vise_handle_valid(g_followed))
        g_vise.unsubscribe_event(g_followed);
    g_query = {};
    g_followed = {};
    g_tick = {};
    g_vise = {};
}

extern "C" void perpetuity_on_language(bool (*store)(unsigned))
{
    g_store_language.store(store);
}

extern "C" void perpetuity_set_fade(bool on)
{
    g_fade.store(on);
    g_settings_due.store(true);
}

extern "C" void perpetuity_set_language(unsigned n)
{
    g_language.store(n);
    g_settings_due.store(true);
}

extern "C" void perpetuity_set_bank(bool on)
{
    g_bank.store(on);
    g_settings_due.store(true);
}
