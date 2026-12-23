#pragma once
// Which story save the title loaded last. The Windows helper reads this from vise.log; PengVIn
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

    void loaded(std::string_view name, std::uint64_t now) noexcept
    {
        if (!story_slot(name))
            return;
        const std::lock_guard lock(mutex_);
        name.copy(slot_.data(), 8);
        at_ = now;
        known_ = true;
    }

    bool current(std::uint64_t now, std::array<char, 9>& out) const noexcept
    {
        const std::lock_guard lock(mutex_);
        if (!known_ || now < at_ || now - at_ < settle_ms)
            return false;
        out = slot_;
        return true;
    }

private:
    mutable std::mutex mutex_;
    std::array<char, 9> slot_{};
    std::uint64_t at_ = 0;
    bool known_ = false;
};

// The generation in {"generation":N}; 0 when there is none.
inline unsigned generation(std::string_view json) noexcept
{
    constexpr std::string_view key = "\"generation\"";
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

} // namespace perpetuity
