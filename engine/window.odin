package engine

import "core:fmt"
import sdl "vendor:sdl3"

Window :: distinct rawptr

@(private = "file")
WindowData :: struct {
    window:   ^sdl.Window,
    renderer: ^sdl.Renderer,
    texture:  ^sdl.Texture,
    buffer:   Image(Color),
    dim:      [2]i32,
}

init_window :: proc(title: cstring, w, h: i32, s: i32 = 3) -> (Window, bool) {
    data := new(WindowData)

    data.dim = {w, h}

    if !sdl.Init({.VIDEO}) {
        fmt.eprintln("SDL_Init:", sdl.GetError())
        return {}, false
    }

    if !sdl.CreateWindowAndRenderer(title, w * s, h * s, {.HIGH_PIXEL_DENSITY, .RESIZABLE}, &data.window, &data.renderer) {
        fmt.eprintln("window:", sdl.GetError())
        return {}, false
    }
    sdl.SetRenderVSync(data.renderer, 1)
    sdl.SetRenderLogicalPresentation(data.renderer, w * s, h * s, .LETTERBOX)

    data.texture = sdl.CreateTexture(data.renderer, .ABGR8888, .STREAMING, w, h)
    if data.texture == nil {
        fmt.eprintln("texture:", sdl.GetError())
        return {}, false
    }
    sdl.SetTextureScaleMode(data.texture, .NEAREST)

    data.buffer = new_image(Color, cast([2]int)[2]i32{w, h})

    return cast(Window)data, true
}

destroy_window :: proc(w: Window) {
    data := cast(^WindowData)w

    destroy_image(data.buffer)
    sdl.DestroyTexture(data.texture)
    sdl.DestroyRenderer(data.renderer)
    sdl.DestroyWindow(data.window)
    sdl.Quit()

    free(data)
}

poll_events :: proc() -> (sdl.Event, bool) {
    event: sdl.Event
    for sdl.PollEvent(&event) do return event, true
    return {}, false
}

window_update_buffer :: proc(w: Window) {
    data := cast(^WindowData)w

    sdl.UpdateTexture(data.texture, nil, raw_data(data.buffer.pixels), data.dim.x * size_of(u32))
    sdl.RenderClear(data.renderer)
    sdl.RenderTexture(data.renderer, data.texture, nil, nil)
    sdl.RenderPresent(data.renderer)
}

get_window_buffer :: proc(w: Window) -> ^Image(Color) {
    data := cast(^WindowData)w

    return &data.buffer
}
