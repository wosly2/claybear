package main

import "core:fmt"
import "core:math"
import "core:mem"
import "core:time"
import e "engine"
import sdl "vendor:sdl3"

W :: 30
H :: 30

S :: 200

AppState :: struct {
    app_should_close: bool,
}

_main :: proc() {
    app := AppState{}

    window, ok := e.init_window("claybear", W * S, H * S, 1)
    if !ok do return
    defer e.destroy_window(window)

    buf := e.get_window_buffer(window)

    {
        timed("rasterizer")

        e.draw_triangle_bary(
            buf,
            {2, 3} * S,
            {8, 28} * S,
            {20, 11} * S,
            e.alpha(e.RED, 0xff / 2),
            e.alpha(e.GREEN, 0xff / 2),
            e.alpha(e.BLUE, 0xff / 2),
        )
    }

    for {
        for event in e.poll_events() {
            if (event.type == .KEY_DOWN && event.key.scancode == .ESCAPE) || event.type == .QUIT do app.app_should_close = true
        }

        if app.app_should_close do break

        e.fill_image(buf, e.WHITE)

        e.draw_triangle_bary(
            buf,
            {2, 3} * S,
            {8, 28} * S,
            {20, 11} * S,
            e.alpha(e.RED, 0xff / 2),
            e.alpha(e.GREEN, 0xff / 2),
            e.alpha(e.BLUE, 0xff / 2),
        )

        e.window_update_buffer(window)
        free_all(context.temp_allocator)
    }
}

@(deferred_in_out = timed_end)
timed :: proc(name: string) -> time.Tick {
    return time.tick_now()
}

timed_end :: proc(name: string, start: time.Tick) {
    fmt.printfln("%s finished in %v", name, time.tick_since(start))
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
