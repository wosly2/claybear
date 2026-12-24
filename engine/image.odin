package engine

import "core:fmt"
import img "core:image"
import "core:slice"

import _ "core:image/bmp"
import _ "core:image/jpeg"
import _ "core:image/png"


Image :: struct(T: typeid) {
    dim:    [2]int,
    pixels: []T,
}

new_image :: proc($T: typeid, dim: [2]int) -> Image(T) {
    return Image(T){dim, make([]T, dim.x * dim.y)}
}

destroy_image :: proc(i: Image($T)) {
    delete(i.pixels)
}


fill_image :: proc(i: ^Image($T), value: T) {
    slice.fill(i.pixels, value)
}

is_on_image :: proc(i: ^Image($T), p: [2]int) -> bool {
    return !(0 > p.x || p.x >= i.dim.x || 0 > p.y || p.y >= i.dim.y)
}

image_index_uc :: proc(i: ^Image($T), p: [2]int) -> int {
    return (i.dim.y - 1 - p.y) * i.dim.x + p.x
}

image_index :: proc(i: ^Image($T), p: [2]int) -> Maybe(int) {
    if is_on_image(i, p) {
        return image_index_uc(i, p)
    }
    return nil
}

get_pixel :: proc(i: ^Image($T), p: [2]int) -> Maybe(T) {
    return i.pixels[image_index(i, p).?]
}

set_pixel :: proc(i: ^Image($T), p: [2]int, value: T) -> bool {
    when T == Color {
        i.pixels[image_index(i, p).? or_return] = blend_over(value, get_pixel(i, p).? or_return)
    } else {
        i.pixels[image_index(i, p).? or_return] = value
    }

    return true
}

map_image :: proc(i: ^Image($T), f: proc(p: T) -> $E) {
    for pixel, idx in i.pixels {
        i.pixels[idx] = f(pixel)
    }
}

blit_image :: proc(src, dst: ^Image($T), dp: [2]int) {
    if dp.x >= dst.dim.x || dp.y >= dst.dim.y do return

    copy_width := min(src.dim.x, dst.dim.x - dp.x)
    copy_height := min(src.dim.y, dst.dim.y - dp.y)

    for src_y_offset in 0 ..< copy_height {
        dst_idx := image_index_uc(dst, {dp.x, dp.y + src_y_offset})
        src_idx := image_index_uc(src, {0, src_y_offset})

        src_row := src.pixels[src_idx:src_idx + copy_width]
        dst_row := dst.pixels[dst_idx:dst_idx + copy_width]

        when T == Color {
            for c, i in src_row {
                switch c.a {
                case 0x00:
                case 0xff: dst_row[i] = c
                case: dst_row[i] = blend_over(c, dst_row[i])
                }
            }
        } else {
            copy_slice(dst_row, src_row)
        }

    }
}

load_color_image :: proc(path: string) -> (Image(Color), bool) {
    file_image, err := img.load_from_file(path)
    if err != nil {
        fmt.eprintfln("Failed to open image @ %s", path)
        return {}, false
    }
    defer img.destroy(file_image)

    pixels, ok := img.to_rgba(file_image)
    if !ok {
        fmt.eprintfln("Failed to interpret image as RGBA @ %s", path)
        return {}, false
    }

    return Image(Color){{file_image.width, file_image.height}, slice.clone(pixels)}, true
}
