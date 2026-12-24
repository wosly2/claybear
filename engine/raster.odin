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

Scan :: struct {
    left_max, right_min:   int,
    left_bary, right_bary: [3]f32,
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

    scans := make([]Scan, (top.y - bot.y) + 1, allocator)
    slice.fill(scans, Scan{-999999999999, 999999999999, 0, 0})

    if mid_is_left {
        for p, i in high {s := &scans[top.y - p.y]; l := high_lerps[i]; if p.x > s.left_max do s.left_max, s.left_bary = p.x, wt * l.x + wm * l.y}
        for p, i in low {s := &scans[top.y - p.y]; l := low_lerps[i]; if p.x > s.left_max do s.left_max, s.left_bary = p.x, wm * l.x + wb * l.y}
        for p, i in long {s := &scans[top.y - p.y]; l := long_lerps[i]; if p.x < s.right_min do s.right_min, s.right_bary = p.x, wt * l.x + wb * l.y}
    } else {
        for p, i in high {s := &scans[top.y - p.y]; l := high_lerps[i]; if p.x < s.right_min do s.right_min, s.right_bary = p.x, wt * l.x + wm * l.y}
        for p, i in low {s := &scans[top.y - p.y]; l := low_lerps[i]; if p.x < s.right_min do s.right_min, s.right_bary = p.x, wm * l.x + wb * l.y}
        for p, i in long {s := &scans[top.y - p.y]; l := long_lerps[i]; if p.x > s.left_max do s.left_max, s.left_bary = p.x, wt * l.x + wb * l.y}
    }

    total := len(high) + len(low) + len(long)
    for s in scans do total += max(0, s.right_min - s.left_max - 1)
    reserve(&points, total)
    reserve(&barys, total)

    for s, i in scans {
        y := top.y - i
        inc := 1 / (f32(s.right_min - s.left_max))
        t := inc
        for x in s.left_max + 1 ..< s.right_min {
            append(&points, {x, y})
            append(&barys, s.left_bary * (1 - t) + s.right_bary * t)
            t += inc
        }
    }

    seen := make(map[[2]int]struct{}, allocator = allocator)

    // vertices go first so we can be exact
    emit(&points, &barys, &seen, a, {1, 0, 0})
    emit(&points, &barys, &seen, b, {0, 1, 0})
    emit(&points, &barys, &seen, c, {0, 0, 1})

    for p, i in high {l := high_lerps[i]; emit(&points, &barys, &seen, p, wt * l.x + wm * l.y)}
    for p, i in low {l := low_lerps[i]; emit(&points, &barys, &seen, p, wm * l.x + wb * l.y)}
    for p, i in long {l := long_lerps[i]; emit(&points, &barys, &seen, p, wt * l.x + wb * l.y)}

    return
}
