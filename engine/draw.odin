package engine

draw_line :: proc(i: ^Image($T), a, b: [2]int, value: T, allocator := context.temp_allocator) {
    for p in line(a, b, allocator) do set_pixel(i, p, value)
}

draw_triangle :: proc(i: ^Image($T), a, b, c: [2]int, value: T, allocator := context.temp_allocator) {
    for p in triangle(a, b, c, allocator) do set_pixel(i, p, value)
}

draw_triangle_bary :: proc(i: ^Image($T), pa, pb, pc: [2]int, a, b, c: T, allocator := context.temp_allocator) {
    points, barys := triangle(pa, pb, pc, allocator)
    for p, n in points do set_pixel(i, p, bary(a, b, c, barys[n]))
}
