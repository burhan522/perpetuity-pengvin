#pragma once
// Which story save the title loaded last, and which it wrote last. The Windows helper reads this from vise.log; PengVIn
// tells a mod about every save read directly, so nothing has to be parsed here.
#include <array>
#include <cstdint>
#include <mutex>
#include <string_view>

namespace perpetuity {

inline bool story_slot(std::string_view name) noexcept
{
    return name.size() == 8 && name.starts_with("SARC") &&
           name.find_first_not_of("0123456789", 4) == std::string_view::npos;
}

class SlotTracker {
public:
    // A read is answered only once it has settled: VISE counts its generation in its own watcher of
    // the same read, and an answer in between could name the new save for the old generation.
    static constexpr std::uint64_t settle_ms = 500;

    // A story save that was written, for the script. It comes back in `followed`.
    struct Saved {
        std::array<char, 9> slot{};
        unsigned generation = 0; // the load the script was last answered for
        unsigned load = 0;       // the read the write came after
    };

    void loaded(std::string_view name, std::uint64_t now) noexcept
    {
        if (!story_slot(name))
            return;
        const std::lock_guard lock(mutex_);
        read_ = {};
        name.copy(read_.data(), 8);
        at_ = now;
        ++load_;
        // What was written before this load belongs to the playthrough that was left.
        writing_ = saved_ = {};
    }

    // An update of a story save was submitted; it counts once it is accepted.
    void writing(std::string_view name) noexcept
    {
        if (!story_slot(name))
            return;
        const std::lock_guard lock(mutex_);
        name.copy(writing_.data(), 8);
    }

    void written(std::string_view name, bool accepted) noexcept
    {
        const std::lock_guard lock(mutex_);
        if (!story_slot(name) || name != std::string_view(writing_.data()))
            return;
        if (accepted)
            saved_ = writing_;
        writing_ = {};
    }

    // The story save written last, once per write. Nothing before the script has asked for its slot.
    bool take_saved(Saved& out) noexcept
    {
        const std::lock_guard lock(mutex_);
        if (saved_[0] == 0 || generation_ == 0)
            return false;
        out = {saved_, generation_, load_};
        saved_ = {};
        return true;
    }

    // It could not be told: again on the next tick, unless something newer came or another save was loaded.
    void untake(const Saved& saved) noexcept
    {
        const std::lock_guard lock(mutex_);
        if (saved_[0] == 0 && saved.load == load_)
            saved_ = saved.slot;
    }

    // The script keeps its campaign under this save now, so a reloaded script has to be told the same one.
    void followed(std::string_view name, unsigned generation, unsigned load) noexcept
    {
        if (!story_slot(name))
            return;
        const std::lock_guard lock(mutex_);
        if (generation != 0 && generation == generation_ && load == load_)
            name.copy(slot_.data(), 8);
    }

    // The save the campaign of this load belongs to: the one that was read, or the one it followed into.
    bool current(std::uint64_t now, unsigned generation, std::array<char, 9>& out) noexcept
    {
        const std::lock_guard lock(mutex_);
        if (generation == 0 || read_[0] == 0 || now < at_ || now - at_ < settle_ms)
            return false;
        if (generation != generation_) {
            generation_ = generation;
            slot_ = read_;
        }
        out = slot_;
        return true;
    }

private:
    mutable std::mutex mutex_;
    std::array<char, 9> read_{};
    std::array<char, 9> slot_{};
    std::array<char, 9> writing_{};
    std::array<char, 9> saved_{};
    std::uint64_t at_ = 0;
    unsigned generation_ = 0;
    unsigned load_ = 0;
};

// The number behind a quoted key, as in {"generation":N}; 0 when there is none.
inline unsigned number(std::string_view json, std::string_view key) noexcept
{
    auto at = json.find(key);
    if (at == std::string_view::npos)
        return 0;
    at += key.size();
    while (at < json.size() && (json[at] == ' ' || json[at] == ':'))
        ++at;
    std::uint64_t value = 0;
    while (at < json.size() && json[at] >= '0' && json[at] <= '9') {
        value = value * 10 + static_cast<unsigned>(json[at++] - '0');
        if (value > 0xffffffffu)
            return 0;
    }
    return static_cast<unsigned>(value);
}

// The save name behind "slot"; empty when there is none.
inline std::string_view slot_name(std::string_view json) noexcept
{
    const auto key = json.find("\"slot\"");
    const auto at = key == std::string_view::npos ? key : json.find("\"SARC", key);
    return at == std::string_view::npos ? std::string_view{} : json.substr(at + 1, 8);
}

} // namespace perpetuity
