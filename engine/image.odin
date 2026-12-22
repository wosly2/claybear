package engine

import "core:fmt"
import img "core:image"
import "core:slice"


import _ "core:image/bmp"
import _ "core:image/jpeg"
import _ "core:image/png"


// ======
// images
// ======

Vec2i :: [2]int

Image :: struct(T: typeid) {
	dim:    Vec2i,
	pixels: []T,
}

new_image :: proc($T: typeid, dim: Vec2i) -> Image(T) {
	return Image(T){dim, make([]T, dim.x * dim.y)}
}

destroy_image :: proc(i: Image($T)) {
	delete(i.pixels)
}


fill_image :: proc(i: ^Image($T), value: T) {
	slice.fill(i.pixels, value)
}

is_on_image :: proc(i: ^Image($T), p: Vec2i) -> bool {
	return !(0 > p.x || p.x >= i.dim.x || 0 > p.y || p.y >= i.dim.y)
}

image_index_uc :: proc(i: ^Image($T), p: Vec2i) -> int {
	return (i.dim.y - 1 - p.y) * i.dim.x + p.x
}

image_index :: proc(i: ^Image($T), p: Vec2i) -> Maybe(int) {
	if is_on_image(i, p) {
		return image_index_uc(i, p)
	}
	return nil
}

get_pixel :: proc(i: ^Image($T), p: Vec2i) -> Maybe(T) {
	return i.pixels[image_index(i, p).?]
}

set_pixel :: proc(i: ^Image($T), p: Vec2i, value: T) -> bool {
	i.pixels[image_index(i, p).? or_return] = value
	return true
}

map_image :: proc(i: ^Image($T), f: proc(p: T) -> $E) -> Image(E) {
	out := new_image(E, i.dim)
	for pixel, idx in i.pixels {
		out.pixels[idx] = f(pixel)
	}

	return out
}

blit_image :: proc(src, dest: ^Image($T), dp: Vec2i) {
	if dp.x >= dest.dim.x || dp.y >= dest.dim.y do return

	copy_width := min(src.dim.x, dest.dim.x - dp.x)
	copy_height := min(src.dim.y, dest.dim.y - dp.y)

	for src_y_offset in 0 ..< copy_height {
		dest_idx := image_index_uc(dest, {dp.x, dp.y + src_y_offset})
		src_idx := image_index_uc(src, {0, src_y_offset})

		src_row := src.pixels[src_idx:src_idx + copy_width]
		dest_row := dest.pixels[dest_idx:dest_idx + copy_width]

		copy_slice(dest_row, src_row)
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

// ======
// colors
// ======

Color :: [4]byte
