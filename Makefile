RISCV_GCC ?= riscv32-unknown-elf-gcc
RISCV_OBJCOPY ?= riscv32-unknown-elf-objcopy
IVERILOG ?= iverilog
VVP ?= vvp
HOST_CC ?= cc

.PHONY: test test-m test-rv32i test-random random-asm test-recursive recursive-asm test-generated legacy
test: build/integration.hex test-m test-rv32i test-random test-recursive test-generated
	mkdir -p build
	$(IVERILOG) -g2012 -I src -s integration_tb -o build/integration_sim src/*.v tests/small/integration_tb.v
	$(VVP) build/integration_sim

build/integration.hex: tests/small/integration.c tests/support/start.S tests/support/linker.ld tests/support/bin_to_hex.py
	mkdir -p build
	$(RISCV_GCC) -march=rv32im -mabi=ilp32 -O2 -ffreestanding -nostdlib -fno-builtin -Wl,-T,tests/support/linker.ld -o build/integration.elf tests/support/start.S tests/small/integration.c
	$(RISCV_OBJCOPY) -O binary build/integration.elf build/integration.bin
	python3 tests/support/bin_to_hex.py build/integration.bin build/integration.hex

build/rv32i_base.hex: tests/small/rv32i_base.S tests/support/linker.ld tests/support/bin_to_hex.py
	mkdir -p build
	$(RISCV_GCC) -march=rv32i -mabi=ilp32 -nostdlib -ffreestanding -Wl,-T,tests/support/linker.ld -o build/rv32i_base.elf tests/small/rv32i_base.S
	$(RISCV_OBJCOPY) -O binary build/rv32i_base.elf build/rv32i_base.bin
	python3 tests/support/bin_to_hex.py build/rv32i_base.bin build/rv32i_base.hex

build/rv32i_traps.hex: tests/small/rv32i_traps.S tests/support/linker.ld tests/support/bin_to_hex.py
	mkdir -p build
	$(RISCV_GCC) -march=rv32i -mabi=ilp32 -nostdlib -ffreestanding -Wl,-T,tests/support/linker.ld -o build/rv32i_traps.elf tests/small/rv32i_traps.S
	$(RISCV_OBJCOPY) -O binary build/rv32i_traps.elf build/rv32i_traps.bin
	python3 tests/support/bin_to_hex.py build/rv32i_traps.bin build/rv32i_traps.hex

test-rv32i: build/rv32i_traps.hex build/rv32i_base.hex
	mkdir -p build
	$(IVERILOG) -g2012 -I src -s rv32i_base_tb -o build/rv32i_base_sim src/*.v tests/small/rv32i_base_tb.v
	$(VVP) build/rv32i_base_sim
	$(IVERILOG) -g2012 -I src -s rv32i_trap_tb -o build/rv32i_trap_sim src/*.v tests/small/rv32i_trap_tb.v
	$(VVP) build/rv32i_trap_sim

test-m:
	mkdir -p build
	$(IVERILOG) -g2012 -I src -s m_unit_tb -o build/m_unit_sim src/M_Unit.v tests/small/m_unit_tb.v
	$(VVP) build/m_unit_sim

random-asm:
	$(RISCV_GCC) -march=rv32im -mabi=ilp32 -Os -ffreestanding -nostdlib -fno-builtin -S -o testcase/random_250.s testcase/random_250.c

build/random_250.hex: random-asm tests/support/start.S tests/support/linker.ld tests/support/bin_to_hex.py
	mkdir -p build
	$(RISCV_GCC) -march=rv32im -mabi=ilp32 -Os -ffreestanding -nostdlib -fno-builtin -Wl,-T,tests/support/linker.ld -o build/random_250.elf tests/support/start.S testcase/random_250.s
	$(RISCV_OBJCOPY) -O binary build/random_250.elf build/random_250.bin
	python3 tests/support/bin_to_hex.py build/random_250.bin build/random_250.hex

build/random_250.expected: testcase/random_250.c
	mkdir -p build
	$(HOST_CC) -std=c99 -O2 -DHOST_TEST -o build/random_250_host testcase/random_250.c
	build/random_250_host > build/random_250.expected

test-random: build/random_250.hex build/random_250.expected
	mkdir -p build
	$(IVERILOG) -g2012 -I src -s random_250_tb -o build/random_250_sim src/*.v tests/random_250_tb.v
	$(VVP) build/random_250_sim

recursive-asm:
	$(RISCV_GCC) -march=rv32im -mabi=ilp32 -Os -fno-optimize-sibling-calls -ffreestanding -nostdlib -fno-builtin -S -o testcase/recursive_stress.s testcase/recursive_stress.c

build/recursive_stress.hex: recursive-asm tests/support/start.S tests/support/linker.ld tests/support/bin_to_hex.py
	mkdir -p build
	$(RISCV_GCC) -march=rv32im -mabi=ilp32 -Os -fno-optimize-sibling-calls -ffreestanding -nostdlib -fno-builtin -Wl,-T,tests/support/linker.ld -o build/recursive_stress.elf tests/support/start.S testcase/recursive_stress.s
	$(RISCV_OBJCOPY) -O binary build/recursive_stress.elf build/recursive_stress.bin
	python3 tests/support/bin_to_hex.py build/recursive_stress.bin build/recursive_stress.hex

build/recursive_stress.expected: testcase/recursive_stress.c
	mkdir -p build
	$(HOST_CC) -std=c99 -O2 -fno-optimize-sibling-calls -DHOST_TEST -o build/recursive_stress_host testcase/recursive_stress.c
	build/recursive_stress_host > build/recursive_stress.expected

test-recursive: build/recursive_stress.hex build/recursive_stress.expected
	mkdir -p build
	$(IVERILOG) -g2012 -I src -s recursive_stress_tb -o build/recursive_stress_sim src/*.v tests/recursive_stress_tb.v
	$(VVP) build/recursive_stress_sim

test-generated:
	python3 tests/generated_programs.py $(RISCV_GCC) $(RISCV_OBJCOPY) $(IVERILOG) $(VVP)

legacy:
	mkdir -p build wave
	$(IVERILOG) -g2012 -I src -s CPU_tb -o build/cpu_sim src/*.v
	$(VVP) build/cpu_sim
