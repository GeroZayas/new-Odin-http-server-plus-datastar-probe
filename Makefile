run:
	odin run .

build:
	odin build . -out:main

scratch:
	odin run scratch_buffer/scratch_buffer.odin -file

scratch-build:
	odin build scratch_buffer/scratch_buffer.odin -file -debug -out:scratch_buffer/scratch_buffer