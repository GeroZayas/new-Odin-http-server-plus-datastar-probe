> VER ESTAS SLIDES: https://docs.google.com/presentation/d/1KQvW2p0OP-qUtcAdtNjTANjjSiq5OtAYgA4Qf0uw4yo/edit?usp=sharing

What is the problem I am trying to solve?

Keep an open connection and update the html elements in a loop, being able to use sleep.

is there an nbio element to the request?
if there is one, can I use some procedure from nbio to timeout a bit?

---

- Qué esto de `Scanner`?
- Qué es "async backpressure"?

---

27 dic 2026

- How to get the method?

To PARSE the METHOD:

```odin
@(require_results)
method_parse :: proc(m: string) -> (method: Method, ok: bool) #no_bounds_check {
    for r in Method {
        if _method_strings[r] == m {
            return r, true
        }
    }
    return nil, false
}
```

---

To get the QUERY:

```odin
http.query_get(ctx, "datastar")
```

---

How to BUFFER the BODY?

You have to call body_parser(...) and then
body_parser_collect(...)

```odin
http.body_parser(ctx, {proc(ctx: ^http.Ctx){
    body, ok := http.body_parser_collect(ctx)
    body_captured = body
}})
```

---

28 dic 2026

Estoy tratando de entender lo de TINA en cuanto a los Eventos, y por qué razón
en el SDK de Datastar para Tina, en el ejemplo de Hello World, se hace un switch
sobre los eventos, para poder traducir eso en el sdk que estoy preparando yo.

En el ejemplo se tiene una ruta así:

http.get_event("/api/hello-world", hello_world, state_size = u16(size_of(Hello_State)))

Aquí lo importnte es ver lo del get_event:

```odin
get_event :: #force_inline proc "contextless" (
    pattern: string,
    handler: Route_Event_Handler,
    state_size: u16 = 0,
    body_size_max: u32 = 0,
    body_mode: Route_Body_Mode = .None,
    ) -> Route {
    return \_build_event_route(pattern, handler, {.GET}, state_size, body_size_max, body_mode)
}
```

El hello_world es el Route_Event_Handler
que lo que hace es esto:

```odin
Route_Event_Handler :: #type proc(
    event: Route_Event,
    request: ^Request,
    response: ^Response,
    route_context: Route_Context,
    state: rawptr,
    ) -> Route_Step
```

y devuelve uno de estos:

```odin
Route_Step :: enum u8 {
    Flush,
    Flush_Final,
    Read_Body,
    Close,
    Expect_Application,
}
```

---

Estoy tratando de entender por qué en Tina se devuelven estos `Route_Step` y entender por qué se usan de esa manera en el ejemplo de Data-star suyo. Para ver si lo necesito con el Http Server core package o no y replicarlo lo mejor posible en g_datastar.

```odin
Route_Event :: union {
    Request_Start,
    Body_Chunk,
    Send_Ready,
    Peer_Closed,
    Server_Drain,
    Application_Reply,
    Application_Notification,
}
```


