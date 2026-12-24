package engine

bary :: proc {
    bary_color,
    bary_generic,
}

bary_generic :: proc(a, b, c: $T, bary: [3]f32) -> T {
    return (bary.x * a) + (bary.y * b) + (bary.z * c)
}
