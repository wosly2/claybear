package engine

import "core:math"
import "core:slice"

Color :: [4]byte
Colorf :: [4]f32

// RED :: Color{214, 126, 126, 255}
// ORANGE :: Color{229, 165, 120, 255}
// YELLOW :: Color{232, 211, 140, 255}
// GREEN :: Color{143, 188, 143, 255}
// TEAL :: Color{120, 180, 175, 255}
// BLUE :: Color{130, 164, 204, 255}
// PURPLE :: Color{167, 144, 190, 255}
// PINK :: Color{222, 160, 180, 255}
// BROWN :: Color{168, 138, 115, 255}
//
// WHITE :: Color{240, 237, 230, 255}
// GRAY :: Color{150, 148, 145, 255}
// BLACK :: Color{45, 43, 48, 255}

RED :: Color{255, 0, 0, 255}
ORANGE :: Color{255, 165, 0, 255}
YELLOW :: Color{255, 255, 0, 255}
GREEN :: Color{0, 255, 0, 255}
TEAL :: Color{0, 128, 128, 255}
BLUE :: Color{0, 0, 255, 255}
PURPLE :: Color{128, 0, 128, 255}
PINK :: Color{255, 192, 203, 255}
BROWN :: Color{139, 69, 19, 255}

WHITE :: Color{255, 255, 255, 255}
GRAY :: Color{128, 128, 128, 255}
BLACK :: Color{0, 0, 0, 255}

// bit magic i don't understand
mix_u8 :: #force_inline proc(s, d: u8, a: u16) -> u8 {
    x := u16(s) * a + u16(d) * (255 - a) + 128
    return u8((x + (x >> 8)) >> 8)
}

blend_over :: #force_inline proc(src, dst: Color) -> Color {
    a := u16(src.a)
    return {mix_u8(src.r, dst.r, a), mix_u8(src.g, dst.g, a), mix_u8(src.b, dst.b, a), 255}
}

alpha :: #force_inline proc(c: Color, a: byte) -> Color {
    return {c.r, c.g, c.b, a}
}

lerp_color :: proc(a, b: Color, t: f32) -> Color {
    fa, fb := ([4]f32)(a), ([4]f32)(b)
    o := [4]f32{math.lerp(fa.r, fb.r, t), math.lerp(fa.g, fb.g, t), math.lerp(fa.b, fb.b, t), math.lerp(fa.a, fb.a, t)}
    return Color(o)
}

lerp_color_2 :: proc(a, b: Color, t: [2]f32) -> Color {
    fa, fb := ([4]f32)(a), ([4]f32)(b)
    o := (t.x * fa) + (t.y * fb)
    return Color(o)
}

bary_color :: proc(a, b, c: Color, bary: [3]f32) -> Color {
    return Color(bary_colorf(Colorf(a), Colorf(b), Colorf(c), bary))
}

bary_colorf :: proc(a, b, c: Colorf, bary: [3]f32) -> Colorf {
    return (bary.x * a) + (bary.y * b) + (bary.z * c)
}
