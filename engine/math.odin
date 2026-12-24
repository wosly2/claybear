package engine

import "core:math"

bary :: proc {
    bary_color,
    bary_colorf,
    bary_generic,
}

bary_generic :: proc(a, b, c: $T, bary: [3]f32) -> T {
    return (bary.x * a) + (bary.y * b) + (bary.z * c)
}

point_on_circle :: proc(center: [2]int, r, theta: f32) -> [2]int {
    return center + {int(r * math.cos(theta)), int(r * math.sin(theta))}
}
