# Five-stage RV32IM CPU

A bare-metal CPU simulation with IF, ID, EX, MEM, and WB stages. It includes forwarding, a two-bit branch predictor, iterative multiply/divide, and an L1 data cache.

## Run

Requires Icarus Verilog, Python 3, and a RISC-V cross-toolchain. From the project's parent directory:

```bash
cd RV32I-Pipeline-CPU
make test
```

If your compiler uses the `riscv64-unknown-elf-` prefix:

```bash
make test RISCV_GCC=riscv64-unknown-elf-gcc RISCV_OBJCOPY=riscv64-unknown-elf-objcopy
```

The suite checks RV32I instructions and traps, RV32M, two C workloads, and 16 generated programs and one corner program against a Python reference. Run a group alone with `make test-rv32i`, `make test-m`, `make test-random`, `make test-recursive`, or `make test-generated`.

`testcase/` holds the large C workloads: `random_250.c` and `recursive_stress.c`. Their assembly files are beside them. Small directed tests, the program generator, and startup files are in `tests/`; generated programs and binaries stay in `build/`.

To try another bare-metal C program, edit `tests/small/integration.c` and run `make test`.

## Limits

- RV32I traps use `trap_valid_o`, `trap_cause_o`, `trap_pc_o`, and `trap_value_o`. The external execution environment resumes with `trap_ack_i` and `trap_resume_pc_i`. Privileged CSRs and interrupts are outside this core.
- `FENCE` preserves ordering for this in-order, write-through memory model. External I/O needs its own ordered interface.
- The instruction ROM is 4 KiB; simulated data memory is 64 KiB. Only 32-bit instructions are supported.
- FPGA timing and WNS have not been measured. The simulated backing memory still needs a board memory interface.
