package engine

import "core:math"
import "core:slice"

Color :: [4]byte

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

blend_over :: proc(src, dst: Color) -> Color {
    d := cast([4]f32)dst
    s := cast([4]f32)src

    t := s.a / 255
    r := math.lerp(d.r, s.r, t)
    g := math.lerp(d.g, s.g, t)
    b := math.lerp(d.b, s.b, t)

    return Color([4]f32{r, g, b, 0xff})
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
    fa, fb, fc := ([4]f32)(a), ([4]f32)(b), ([4]f32)(c)
    o := (bary.x * fa) + (bary.y * fb) + (bary.z * fc)
    return Color(o)
}
