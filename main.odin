package main

import "core:fmt"
import "core:mem"
import "core:time"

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
    run_tracked(run_app)
}
