// World-bot positioning helpers. No client or database state is changed here.
#pragma once
#include <algorithm>
#include <cmath>
#include <optional>
#include <deque>

namespace botnav
{
template <typename Position>
float horizontalDistanceSquared(const Position& a, const Position& b)
{
    const float dx = a.x - b.x;
    const float dz = a.z - b.z;
    return dx * dx + dz * dz;
}

template <typename Position, typename Positions>
bool separated(const Position& candidate, const Positions& occupied, float gap = 1.25f)
{
    for (const auto& other : occupied)
    {
        if (std::abs(candidate.y - other.y) < 2.0f && horizontalDistanceSquared(candidate, other) < gap * gap)
        {
            return false;
        }
    }
    return true;
}

// Prefer the approach side, then try alternating sides. The caller validates
// ground, reservations and a complete route before accepting any candidate.
template <typename Position, typename Accept>
std::optional<Position> chooseCombatPosition(const Position& center, float radius, float angle, float maxRadius, Accept&& accept)
{
    constexpr float pi = 3.14159265358979323846f;
    for (int ring = 0; ring < 2; ++ring)
    {
        const float r = std::min(radius + ring * 0.8f, maxRadius);
        if (ring != 0 && r <= radius + 0.05f)
        {
            break;
        }
        for (int i = 0; i < 16; ++i)
        {
            if (r < 0.01f && i != 0)
            {
                break;
            }
            const int turn = i == 0 ? 0 : ((i + 1) / 2) * (i % 2 ? 1 : -1);
            const float a = angle + turn * pi / 8.0f;
            Position candidate = center;
            candidate.x += std::cos(a) * r;
            candidate.z += std::sin(a) * r;
            if (accept(candidate))
            {
                return candidate;
            }
        }
    }
    return std::nullopt;
}

// Player movement breadcrumbs, rather than facing changes, orient followers.
// A bounded trail also supplies single-file destinations around corners.
template <typename Position>
class FollowTrail
{
    std::deque<Position> points_;
    float initialHeading_ = 0;
public:
    void reset(const Position& point, float heading)
    {
        points_.clear();
        points_.push_back(point);
        initialHeading_ = heading;
    }
    void update(const Position& point)
    {
        if (points_.empty()) reset(point, 0);
        else if (horizontalDistanceSquared(points_.back(), point) >= 0.6f * 0.6f)
        {
            points_.push_back(point);
            if (points_.size() > 64) points_.pop_front();
        }
    }
    const Position& newest() const { return points_.back(); }
    Position behind(float back, float side) const
    {
        Position result = points_.back();
        float dx = std::cos(initialHeading_), dz = std::sin(initialHeading_);
        for (std::size_t i = points_.size() - 1; i > 0; --i)
        {
            const auto& newer = points_[i];
            const auto& older = points_[i - 1];
            const float len = std::sqrt(horizontalDistanceSquared(newer, older));
            if (len < 0.01f) continue;
            dx = (newer.x - older.x) / len;
            dz = (newer.z - older.z) / len;
            if (back <= len)
            {
                const float f = back / len;
                result = newer;
                result.x += (older.x - newer.x) * f;
                result.y += (older.y - newer.y) * f;
                result.z += (older.z - newer.z) * f;
                result.x -= dz * side;
                result.z += dx * side;
                return result;
            }
            back -= len;
            result = older;
        }
        result.x -= dx * back + dz * side;
        result.z -= dz * back - dx * side;
        return result;
    }
};

template <typename Position>
Position followPosition(const FollowTrail<Position>& trail, int slot, bool narrow, float distance)
{
    const float back = std::max(2.5f, distance) + (narrow ? slot : slot / 2) * 1.9f;
    const float side = narrow ? 0.0f : (slot % 2 == 0 ? -0.95f : 0.95f);
    return trail.behind(back, side);
}

// A point on a nearby floor or across a wall is not a valid walking step.
// A failed projection never falls back to the unchecked requested position.
template <typename Position, typename Project>
bool groundStep(const Position& from, const Position& wanted, Position& result, Project&& project)
{
    Position ground = wanted;
    if (!project(from, wanted, ground) || !std::isfinite(ground.x) || !std::isfinite(ground.y) || !std::isfinite(ground.z) ||
        horizontalDistanceSquared(ground, wanted) > 0.15f * 0.15f || std::abs(ground.y - from.y) > 1.5f)
    {
        return false;
    }
    result = ground;
    return true;
}
} // namespace botnav
