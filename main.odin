package main

import "core:fmt"
import "core:math"
import "core:mem"
import e "engine"
import sdl "vendor:sdl3"

W :: 320
H :: 240

AppState :: struct {
	app_should_close: bool,
}

handle_events :: proc(e: sdl.Event, data: rawptr) {
	app := cast(^AppState)data
	if e.type == .QUIT {
		app.app_should_close = true
	}
}

_main :: proc() {
	app := AppState{}

	window, ok := e.init_window(W, H)
	defer e.destroy_window(window)
	if !ok do return


	test_image: e.Image(e.Color)
	test_image, ok = e.load_color_image("./assets/textures/test.png")
	if !ok do panic("failed to load test image!")

	test_image_2: e.Image(e.Color)
	test_image_2, ok = e.load_color_image("./assets/textures/test2.png")
	if !ok do panic("failed to load test image!")

	frame := 0
	for {
		e.window_poll_events(handle_events, &app)

		if app.app_should_close do break

		for y in 0 ..< H {
			for x in 0 ..< W {
				r := u8(u32(x + frame) & 0xFF)
				g := u8(u32(y) & 0xFF)
				b := 0xFF - r

				e.set_pixel(e.get_window_buffer(window), {x, y}, {r, g, b, 0xFF})
			}
		}
		frame += 1

		e.blit_image(&test_image, e.get_window_buffer(window), {10, 40})
		e.blit_image(
			&test_image_2,
			e.get_window_buffer(window),
			{80, 40 + 80 + int(math.round(80 * math.sin(f16(frame) / 10)))},
		)

		e.window_update_buffer(window)
	}

	e.destroy_image(test_image)
	e.destroy_image(test_image_2)
}

run_tracked :: proc(f: proc()) {
	track: mem.Tracking_Allocator
	mem.tracking_allocator_init(&track, context.allocator)
	defer mem.tracking_allocator_destroy(&track)
	context.allocator = mem.tracking_allocator(&track)

	f()

	for _, leak in track.allocation_map {
		fmt.eprintfln("%v leaked %m", leak.location, leak.size)
	}
}

main :: proc() {
	run_tracked(_main)
}
