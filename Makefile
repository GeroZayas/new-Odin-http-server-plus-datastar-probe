run:
	odin run .

build:
	odin build . -out:main

scratch:
	odin run scratch_buffer/scratch_buffer.odin -file

scratch-build:
	odin build scratch_buffer/scratch_buffer.odin -file -debug -out:scratch_buffer/scratch_buffer

example_g_datastar-build:
	odin build vendor/g_datastar/example_g_datastar.odin -out:example_g_datastar -file -debug