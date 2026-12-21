package engine

import "core:fmt"
import "core:mem"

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

_main :: proc() {
	fmt.println("Hellope!")
}

main :: proc() {
	run_tracked(_main)
}
