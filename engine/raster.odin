package engine

import "core:slice"

line :: proc(a, b: [2]int, allocator := context.temp_allocator) -> (points: [][2]int) {
    n := max(abs(a.x - b.x), abs(a.y - b.y)) + 1
    points = make([][2]int, n, allocator)

    dx := abs(a.x - b.x)
    sx := 1 if a.x < b.x else -1
    dy := -abs(a.y - b.y)
    sy := 1 if a.y < b.y else -1

    error := dx + dy

    p := a

    for i in 0 ..< n {
        points[i] = p

        e2 := 2 * error
        if e2 >= dy {
            if p.x == b.x do break
            error += dy
            p.x += sx
        }
        if e2 <= dx {
            if p.y == b.y do break
            error += dx
            p.y += sy
        }
    }

    return points
}

lerps :: proc(n: int, allocator := context.temp_allocator) -> [][2]f32 {
    lerps := make([][2]f32, n, allocator)

    inc := 1 / f32(n - 1)
    l: f32 = 0
    for i in 0 ..< n {
        lerps[i] = {1 - l, l}
        l += inc
    }

    return lerps
}

Span :: struct {
    x_min, x_max:       int,
    min_bary, max_bary: [3]f32,
}

widen :: proc(s: ^Span, x: int, bary: [3]f32) {
    if x < s.x_min do s.x_min, s.min_bary = x, bary
    if x > s.x_max do s.x_max, s.max_bary = x, bary
}

is_left :: #force_inline proc(p, a, b: [2]int) -> bool {
    return (b.x - a.x) * (p.y - a.y) > (b.y - a.y) * (p.x - a.x)
}

emit :: proc(points: ^[dynamic][2]int, barys: ^[dynamic][3]f32, seen: ^map[[2]int]struct{}, p: [2]int, bary: [3]f32) {
    if p in seen^ do return
    seen[p] = {}
    append(points, p)
    append(barys, bary)
}

triangle :: proc(a, b, c: [2]int, allocator := context.temp_allocator) -> (points: [dynamic][2]int, barys: [dynamic][3]f32) {
    points = make([dynamic][2]int, allocator = allocator)
    barys = make([dynamic][3]f32, allocator = allocator)

    if a == b && b == c {
        append(&points, a)
        append(&barys, [3]f32{1, 1, 1} / 3)
        return
    }

    // we need to sort the three points by their Y coordinates.
    // we also need to build the proper structure of the barycentrics
    wt, wm, wb := [3]f32{1, 0, 0}, [3]f32{0, 1, 0}, [3]f32{0, 0, 1}
    top, mid, bot := a, b, c
    if mid.y > top.y do top, mid, wt, wm = mid, top, wm, wt
    if bot.y > mid.y do mid, bot, wm, wb = bot, mid, wb, wm
    if mid.y > top.y do top, mid, wt, wm = mid, top, wm, wt

    high := line(top, mid, allocator)
    low := line(mid, bot, allocator)
    long := line(top, bot, allocator)

    high_lerps := lerps(len(high), allocator)
    low_lerps := lerps(len(low), allocator)
    long_lerps := lerps(len(long), allocator)

    mid_is_left := is_left(mid, bot, top) // the order bot, top matters
    spans := make([]Span, top.y - bot.y + 1, context.temp_allocator)
    for &s in spans do s.x_min, s.x_max = max(int), min(int)

    for p, i in high {l := high_lerps[i]; widen(&spans[top.y - p.y], p.x, wt * l.x + wm * l.y)}
    for p, i in low {l := low_lerps[i]; widen(&spans[top.y - p.y], p.x, wm * l.x + wb * l.y)}
    for p, i in long {l := long_lerps[i]; widen(&spans[top.y - p.y], p.x, wt * l.x + wb * l.y)}

    for s, i in spans {
        width := s.x_max - s.x_min
        for x in s.x_min ..= s.x_max {
            t := f32(x - s.x_min) / f32(width) if width > 0 else 0
            append(&points, [2]int{x, top.y - i})
            append(&barys, s.min_bary * (1 - t) + s.max_bary * t)
        }
    }

    return
}
