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
import "core:os"
import "core:terminal"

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

change_text_handle_fix :: proc(ctx: ^http.Ctx) {
	http.respond_html(
		ctx,
		html = `
        <div id="foo">
            <p class="text-3xl">BILL! The ODIN CREATOR</p>
        </div>
        `,
	)
}

add_new_element_handle_fix :: proc(ctx: ^http.Ctx) {
	http.respond_html(ctx, html = fmt.aprint(`<div id="foo">`, foo_bar_element, `</div>`))
}

make_rawptr_from_string :: proc(data: ^string) -> rawptr {
	res := cast(rawptr)data
	return res
}

change_text_handle_var :: proc(user_data: rawptr, ctx: ^http.Ctx) {
	text := (^string)(user_data)^

	html_change_text = fmt.tprintf(
		`
        <div id="foo"> 
            <p class="text-3xl">%s</p>
        </div>
        `,
		text,
	)
	http.respond_html(ctx, html = html_change_text)
}


html: string
html_change_text: string
json_value: string
text_foo: string

main :: proc() {

	log_file, err_log_file := os.open("log_file.log", os.O_WRONLY | os.O_CREATE | os.O_TRUNC)
	defer os.close(log_file)

	assert(err_log_file == nil)

	context.logger = log.create_file_logger(log_file)

	text_foo = fmt.tprintf("somestring %v %v %v", "value1", "value2", "value3")
	log.debug(text_foo)

	html = load_html_from_string_name("index.html")

	// MAKE THE ROUTER
	r := http.router_make()
	defer http.router_destroy(r)


	// ROUTES
	http.route_get(
		&r,
		"/",
		proc(ctx: ^http.Ctx) {
			log.debug("\n=========================== '/'")
			// log.debug(ctx)
			log.debug(ctx.res)

			http.respond_html(ctx, html)
		},
	)

	http.route_get(&r, "/hello/:name", proc(ctx: ^http.Ctx) {
		log.debug("\n=========================== '/hello/:name'")
		log.debug(ctx)

		log.debug(`---------- http.route_param(ctx, "name" -----------`)
		name := http.route_param(ctx, "name")
		log.debug(name)
		http.respond_plain(ctx, fmt.tprintf("Hello, %s!\n", name))
	})

	http.route_get(&r, "/info", proc(ctx: ^http.Ctx) {
		log.debug("\n===========================  '/info'")
		log.debug(ctx)
		log.debug(http.route_params(ctx))
		http.respond_plain(ctx, fmt.tprintf("This is the info page"))
	})

	http.route_get(&r, "/change-text-fix", change_text_handle_fix)

	text_foo = "THIS IS A LONG ASS TEXT INSIDE TEXT FOO"
	http.route_get(
		&r,
		"/change-text-var",
		http.handler(
			user_data = make_rawptr_from_string(&text_foo),
			handle = change_text_handle_var,
		),
	)

	http.route_get(&r, "/change-signal", proc(ctx: ^http.Ctx) {
		http.respond_plain(
			ctx,
			fmt.tprint(
				"""
                event: datastar-patch-signals
                data: signals {name: "Maximilian", usingDatastar: false, foo: 123, bar: 456, age: 60}\n\n
                """,
			),
		)
	})

	http.route_get(&r, "/add-element", add_new_element_handle_fix)


	port := 2323

	// MAKE THE SERVER
	s := http.server_make({handlers = {http.logged, http.router(&r)}, port = port})

	terminal.set_termination_handler(proc "contextless" (server: rawptr) -> bool {
			return http.shutdown_async((^http.Server)(server))
		}, rawptr(&s))
	defer terminal.set_termination_handler(nil, nil)

	log.info("SERVING IN", port)

	err_listen_serve := http.listen_and_serve(&s)
	fmt.assertf(err_listen_serve == nil, "server error: %v", err_listen_serve)
}
