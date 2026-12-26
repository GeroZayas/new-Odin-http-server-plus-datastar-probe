package http_probe_gero

/*
(gero - dec 2026) Notes about makeing Datastar SDk compatible with the new HTTP Server from `core` Odin package collection 

I need 
- the Request and Response objects
- A way to get the Method 
- get the query value
- decode the query value ?
- set / add headers 
- start a stream 
- 
*/

import "core:fmt"
import http "core:http/server"
import "core:io"
import "core:log"
import "core:nbio"
import "core:net"
import "core:os"
import "core:strings"
import "core:terminal"
import "core:time"
import json "core:encoding/json"
// import datastar "vendor/datastar"

// import gds "vendor/g_datastar"

print := fmt.printfln


// --- HTML Components ---
foo_bar_element := ```
<div id="foo-bar-element" class="p-4 bg-emerald-900 hover:bg-emerald-950 w-150 rounded shadow">
    <div class="text-2xl bg-red-200 hover:bg-red-300 rounded p-2 shadow">
        FOO Element
    </div>
    <br>
    <div class="text-2xl bg-blue-200 hover:bg-blue-300 rounded p-2 shadow">
        BAR Element
    </div>
</div>
```

// --- Useful PROCS ---

load_html_from_string_name :: proc(path: string) -> string {
	html_bytes, err := os.read_entire_file_from_path(path, context.allocator)
	html := string(html_bytes)
	return html
}

make_rawptr_from_string :: proc(data: ^string) -> rawptr {
	res := cast(rawptr)data
	return res
}

print_request_response_insides :: proc(ctx: ^http.Ctx) {
	print("REQUEST BUDGET: \n%v\n", ctx.req.budget)
	print("REQUEST LINE: \n%v\n", ctx.req.line)
	print("REQUEST CONSUMED BODY: \n%v\n", ctx.req.has_consumed_body)
	print("REQUEST HEADERS: \n%v\n", ctx.req.headers)

	datastar_req: bool = false

	for spot, value in ctx.req.headers.spots {
		if spot.key != "" {
			print("SPOT %v", spot)
		}
		if spot.key == "Datastar-Request" && spot.value == "true" {
			datastar_req = true
		}
	}

	if datastar_req {
		print("Datastar-Request is TRUE!")
	}

	print("REQUEST HEADERS METHOD: \n%v\n", ctx.req.line.method)
	print("=============================================================")
	print("RESPONSE BUDGET: \n%v\n", ctx.res.budget)
	print("RESPONSE STATUS: \n%v\n", ctx.res.status)
	print("RESPONSE HEADERS: \n%v\n", ctx.res.headers)
	print("RESPONSE: \n%v\n", ctx.res)

	buffer := ctx.res._buf
	buffer_str := strings.clone_from_bytes(buffer[:])
	print("BUFFER = %v", buffer)
	print("BUFFER Type Of = %v", typeid_of(type_of(buffer)))
	print("BUFFER String =\n\n%s\n", buffer_str)
}

//  ========================================================================
// from datastar

Read_Signals_Error :: enum {
	None,
	Missing_Datastar_Query,
	Invalid_Percent_Encoding,
	Invalid_JSON,
	Unsupported_Method,
}


//  ========================================================================


Signals :: struct {
    name: string,
    newName: string,
    age: union{i32, f32},
    usingDatastar: bool
}

html: string
html_change_text: string
json_value: string
text_foo: string = signals_decoded
signals_decoded: string
foo: [][]u8
some_user_data := """
	event: datastar-patch-signals
	data: signals {name: "THIS IS THE NEW USER DATA"}\n\n
	"""

loop_size :: proc(ctx: ^http.Ctx, err: nbio.Send_File_Error){
    some_user_data1 := """
    event: datastar-patch-elements
    data: elements <h1 class="text-3xl" id="foo-bar-element">
    data: elements     I’m sorry, Dave. I’m afraid I can’t do that.
    data: elements </h1>


    """
    foo_text := fmt.tprintf("text-%vxl", 0)
    for i in 1..=10 {
        foo_text = fmt.tprintf("text-%vxl", i)
        print(foo_text)
    }
    http.send(ctx, [][]u8{transmute([]u8)foo_text})
}

print_nice :: proc(text: string){
    text_length: int = len(text)
    sep := strings.repeat("=", text_length + 4)
    fmt.println(sep)
    fmt.printfln("| %v |", text)
    fmt.println(sep)
    }

cool_loop :: proc(num : int, selector: string, extra: string) -> string{
    some_user_data := fmt.tprintf("""
        event: datastar-patch-elements
        data: elements <h1 class="text-%vxl text-blue-300" id="%s">
        data: elements    USER DATA %s
        data: elements </h1>


        """, num, selector, extra)
        return some_user_data
}


//  ========================================================================
main :: proc() {
	log_file, err_log_file := os.open("log_file.log", os.O_WRONLY | os.O_CREATE | os.O_TRUNC)
	defer os.close(log_file)

	assert(err_log_file == nil)
	context.logger = log.create_file_logger(log_file)

	// html = load_html_from_string_name("index.html")
	html = #load("index.html")

	// ========================================================================
	// MAKE THE ROUTER
	r := http.router_make()
    print_nice("JUST CREATED R:")
    fmt.println(r, "\n")
	defer http.router_destroy(r)

	// ========================================================================
	// ROUTES
	http.route_get(&r, "/", proc(ctx: ^http.Ctx) {
		http.respond_html(ctx, html)
	})
    

	http.route_get(&r, "/change-name-input", proc(ctx: ^http.Ctx) {
		signals_decoded, has_query := http.query_get(ctx, "datastar")
		print("query %v", signals_decoded)
        signals : Signals
        if err := json.unmarshal(transmute([]u8)signals_decoded, &signals, allocator = context.allocator); err != nil {
		}
        print("======================( signals )============================")
        print(signals.name)
        print(signals.newName)

		http.set_header_string(ctx, "Cache-Control", "no-cache")
		http.set_header_string(ctx, "Connection", "keep-alive")
		http.set_header_string(ctx, "content-type", "text/event-stream")

        sb := strings.builder_make(context.temp_allocator)
        strings.write_string(&sb, "event: datastar-patch-signals\n")
        strings.write_string(&sb, "data: signals ")
        temp_str := fmt.aprintf("{{name: '%v'}}\n\n", signals.newName)
        strings.write_string(&sb, temp_str)       
        final_string := strings.to_string(sb)

        print("==========")
        print("final string %v", final_string)
        print("==========")
		http.respond_plain(ctx = ctx, text = final_string)
	})


    http.route_get(&r, "/rotate-names", proc(ctx: ^http.Ctx) {
        print("======================( CALLING: /rotate-names) ============================")
		signals_decoded, has_query := http.query_get(ctx, "datastar")
		// print("query %v", signals_decoded)
        signals : Signals
        if err := json.unmarshal(transmute([]u8)signals_decoded, &signals, allocator = context.allocator); err != nil {
		}

		http.set_header_string(ctx,  "Cache-Control", "no-cache")
		http.set_header_string(ctx, "Connection", "keep-alive")
		http.set_header_string(ctx, "content-type", "text/event-stream")

        nbio.acquire_thread_event_loop()
        defer nbio.release_thread_event_loop()

        print_nice("ABOUT TO CALL send")
        on_sent :: proc(ctx: ^http.Ctx, err: http.Send_Error){
            time.sleep(100*time.Millisecond)
            print("Two seconds have passed")

        }
        streaming := http.wants_body(ctx)

        some_user_data1 := cool_loop(10, "foo-bar-element", "ONE 1")
        
        // for i in 0..<20 {
        for i in 1..=9 {
            some_user_data1 = cool_loop(i,  "foo-bar-element", "ONE 1")
            some_user_data2 := cool_loop(i+1,  "foo-bar-element", "TWO 2")
            http.send(ctx, transmute([][]u8){transmute([]u8)some_user_data1}, on_sent)
            http.send(ctx, transmute([][]u8){transmute([]u8)some_user_data2}, on_sent)
        }

        http.respond(ctx)
        
	})


    http.route_get(&r, "/rotate-names-2", proc(ctx: ^http.Ctx) {
        print("======================( CALLING: /rotate-names) ============================")
		signals_decoded, has_query := http.query_get(ctx, "datastar")
		// print("query %v", signals_decoded)
        signals : Signals
        if err := json.unmarshal(transmute([]u8)signals_decoded, &signals, allocator = context.allocator); err != nil {
		}

		http.set_header_string(ctx,  "Cache-Control", "no-cache")
		http.set_header_string(ctx, "Connection", "keep-alive")
		http.set_header_string(ctx, "content-type", "text/event-stream")

        nbio.acquire_thread_event_loop()
        defer nbio.release_thread_event_loop()

        print_nice("ABOUT TO CALL send")
        on_sent :: proc(ctx: ^http.Ctx, err: http.Send_Error){
            time.sleep(100*time.Millisecond)
            print("Two seconds have passed")

        }
        streaming := http.wants_body(ctx)

        some_user_data1 := cool_loop(10,  "baz-element", "THREE 1")
        
        // for i in 0..<20 {
        for i in 1..=9 {
            some_user_data1 = cool_loop(i, "baz-element", "THREE 3")
            some_user_data2 := cool_loop(i+1, "baz-element", "FOUR 4")
            http.send(ctx, transmute([][]u8){transmute([]u8)some_user_data1}, on_sent)
            http.send(ctx, transmute([][]u8){transmute([]u8)some_user_data2}, on_sent)
        }

        http.respond(ctx)
        
	})

    print_nice("ADDED ROUTES R:")
    fmt.println(r, "\n")

	// ========================================================================
	// MAKE THE SERVE
	port := 2323
	s := http.server_make({handlers = {http.logged, http.router(&r)}, port = port})
	log.debug(s)

    print_nice(("SERVER:"))
    fmt.println(s , "\n")

	terminal.set_termination_handler(proc "contextless" (server: rawptr) -> bool {
			return http.shutdown_async((^http.Server)(server))
		}, rawptr(&s))
	defer terminal.set_termination_handler(nil, nil)

	log.info("SERVING IN", port)

	err_listen_serve := http.listen_and_serve(&s)
	fmt.assertf(err_listen_serve == nil, "server error: %v", err_listen_serve)
}
