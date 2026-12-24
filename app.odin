package main

import "core:fmt"
import "core:math"
import "core:time"
import e "engine"
import sdl "vendor:sdl3"

W :: 1080
H :: 720
S :: 1

run_app :: proc() {
    window, ok := e.init_window("claybear", W * S, H * S, 1)
    if !ok do return
    defer e.destroy_window(window)

    buf := e.get_window_buffer(window)

    size := [2]int{W * S, H * S}
    center := size / 2
    radius := f32(min(size.x, size.y)) * 0.45

    red := e.alpha(e.RED, 0x7f)
    green := e.alpha(e.GREEN, 0x7f)
    blue := e.alpha(e.BLUE, 0x7f)

    scene := 1
    paused := false
    angle: f32

    frames := 0
    total: time.Duration
    last_report := time.tick_now()

    main_loop: for {
        for event in e.poll_events() {
            if event.type == .QUIT do break main_loop
            if event.type != .KEY_DOWN || event.key.repeat do continue

            prev := scene
            #partial switch event.key.scancode {
            case .ESCAPE: break main_loop
            case .SPACE: paused = !paused
            case ._1: scene = 1
            case ._2: scene = 2
            case ._3: scene = 3
            case ._4: scene = 4
            }
            if scene != prev {
                frames, total = 0, 0
                last_report = time.tick_now()
            }
        }

        if !paused do angle += 0.01

        e.fill_image(buf, e.WHITE)
        start := time.tick_now()

        switch scene {
        // === BIG TRIANGLE ===
        case 1:
            e.draw_triangle_bary(
                buf,
                e.point_on_circle(center, radius, angle),
                e.point_on_circle(center, radius, angle + math.TAU / 3),
                e.point_on_circle(center, radius, angle + 2 * math.TAU / 3),
                red,
                green,
                blue,
            )

        // === SMALL TRIANGLES ===
        case 2:
            cell := size / 40
            r := f32(min(cell.x, cell.y)) * 0.45
            for y in 0 ..< 40 {
                for x in 0 ..< 40 {
                    c := [2]int{x, y} * cell + cell / 2
                    a := angle + f32(x + y) * 0.2
                    e.draw_triangle_bary(
                        buf,
                        e.point_on_circle(c, r, a),
                        e.point_on_circle(c, r, a + 2.1),
                        e.point_on_circle(c, r, a + 4.2),
                        red,
                        green,
                        blue,
                    )
                }
            }

        // === FAN ===
        case 3:
            for i in 0 ..< 12 {
                a0 := angle * 0.2 + f32(i) * math.TAU / 12
                a1 := angle * 0.2 + f32(i + 1) * math.TAU / 12
                e.draw_triangle_bary(
                    buf,
                    center,
                    e.point_on_circle(center, radius, a0),
                    e.point_on_circle(center, radius, a1),
                    red,
                    red,
                    red,
                )
            }

        // === SLIVERS + DEGENERATES ===
        case 4:
            for i in 0 ..< 24 {
                a := angle * 0.1 + f32(i) * math.TAU / 24
                e.draw_triangle_bary(
                    buf,
                    center,
                    e.point_on_circle(center, radius, a),
                    e.point_on_circle(center, radius, a + 0.01),
                    red,
                    green,
                    blue,
                )
            }
            left := [2]int{size.x / 10, size.y / 20}
            step := [2]int{size.x / 5, 0}

            // co-linear
            e.draw_triangle_bary(buf, left, left + step, left + step * 2, red, green, blue)

            // one pixel
            dot := left + step * 3
            e.draw_triangle_bary(buf, dot, dot, dot, red, green, blue)
        }

        total += time.tick_since(start)
        frames += 1

        if time.tick_since(last_report) >= time.Second {
            fmt.printfln("scene %d: %.2f ms", scene, time.duration_milliseconds(total) / f64(frames))
            frames, total = 0, 0
            last_report = time.tick_now()
        }

        e.window_update_buffer(window)
        free_all(context.temp_allocator)
    }
}
