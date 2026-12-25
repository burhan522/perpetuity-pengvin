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

    void loaded(std::string_view name, std::uint64_t now) noexcept
    {
        if (!story_slot(name))
            return;
        const std::lock_guard lock(mutex_);
        name.copy(slot_.data(), 8);
        at_ = now;
        known_ = true;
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

    // The story save written last, once per write.
    bool take_saved(std::array<char, 9>& out) noexcept
    {
        const std::lock_guard lock(mutex_);
        if (saved_[0] == 0)
            return false;
        out = saved_;
        saved_ = {};
        return true;
    }

    // It could not be told: again on the next tick, unless something newer came.
    void untake(const std::array<char, 9>& name) noexcept
    {
        const std::lock_guard lock(mutex_);
        if (saved_[0] == 0)
            saved_ = name;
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
    std::array<char, 9> writing_{};
    std::array<char, 9> saved_{};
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
