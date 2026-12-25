package scratch_buffer 

import "core:fmt"
import "core:io"

print :: fmt.println

main :: proc(){
    text := "These are the names, John, Paul and Peter"
    names := io.Stream{nil, raw_data(text)}
    print(names)
}