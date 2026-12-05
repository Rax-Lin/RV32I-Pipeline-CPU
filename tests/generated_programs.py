"""Generate deterministic RV32IM programs and independent Python results."""

from pathlib import Path
import random
import subprocess
import sys

MASK = 0xFFFFFFFF
REGISTERS = list(range(5, 13))
ARITHMETIC = (
    "add", "sub", "sll", "slt", "sltu", "xor", "srl", "sra", "or", "and",
    "mul", "mulh", "mulhsu", "mulhu", "div", "divu", "rem", "remu",
)
IMMEDIATE = ("addi", "slti", "sltiu", "xori", "ori", "andi", "slli", "srli", "srai")
MEMORY = ("sb", "sh", "sw", "lb", "lbu", "lh", "lhu", "lw")
BRANCH = ("beq", "bne", "blt", "bge", "bltu", "bgeu")


def u32(value):
    return value & MASK


def s32(value):
    value &= MASK
    return value - 0x100000000 if value & 0x80000000 else value


def signed_quotient(a, b):
    if b == 0:
        return -1
    if a == -0x80000000 and b == -1:
        return a
    quotient = abs(a) // abs(b)
    return -quotient if (a < 0) != (b < 0) else quotient


def arithmetic(name, left, right):
    shift = right & 31
    if name == "add":
        return u32(left + right)
    if name == "sub":
        return u32(left - right)
    if name == "sll":
        return u32(left << shift)
    if name == "slt":
        return int(s32(left) < s32(right))
    if name == "sltu":
        return int(left < right)
    if name == "xor":
        return left ^ right
    if name == "srl":
        return left >> shift
    if name == "sra":
        return u32(s32(left) >> shift)
    if name == "or":
        return left | right
    if name == "and":
        return left & right
    if name == "mul":
        return u32(left * right)
    if name == "mulh":
        return u32((s32(left) * s32(right)) >> 32)
    if name == "mulhsu":
        return u32((s32(left) * right) >> 32)
    if name == "mulhu":
        return u32((left * right) >> 32)
    if name == "div":
        return u32(signed_quotient(s32(left), s32(right)))
    if name == "divu":
        return MASK if right == 0 else left // right
    if name == "rem":
        divisor = s32(right)
        dividend = s32(left)
        if divisor == 0:
            return left
        return u32(dividend - signed_quotient(dividend, divisor) * divisor)
    if name == "remu":
        return left if right == 0 else left % right
    raise ValueError(name)


def immediate(name, left, value):
    if name == "addi":
        return u32(left + value)
    if name == "slti":
        return int(s32(left) < value)
    if name == "sltiu":
        return int(left < u32(value))
    if name == "xori":
        return left ^ u32(value)
    if name == "ori":
        return left | u32(value)
    if name == "andi":
        return left & u32(value)
    if name == "slli":
        return u32(left << value)
    if name == "srli":
        return left >> value
    if name == "srai":
        return u32(s32(left) >> value)
    raise ValueError(name)


def branch_taken(name, left, right):
    if name == "beq":
        return left == right
    if name == "bne":
        return left != right
    if name == "blt":
        return s32(left) < s32(right)
    if name == "bge":
        return s32(left) >= s32(right)
    if name == "bltu":
        return left < right
    if name == "bgeu":
        return left >= right
    raise ValueError(name)


def create_case(seed, output_dir):
    rng = random.Random(seed)
    values = [0, MASK, 0x80000000, 0x7FFFFFFF]
    values += [rng.getrandbits(32) for _ in range(4)]
    registers = dict(zip(REGISTERS, values))
    memory = {}
    code = [
        ".option norvc",
        ".section .text.start",
        ".globl _start",
        "_start:",
    ]
    for register in REGISTERS:
        code.append(f"    li x{register}, {registers[register]}")
    code.append("    li x13, 0x400")

    for step in range(120):
        kind = step % 5
        if kind in (0, 4):
            name = rng.choice(ARITHMETIC)
            rd, rs1, rs2 = (rng.choice(REGISTERS) for _ in range(3))
            left, right = registers[rs1], registers[rs2]
            code.append(f"    {name} x{rd}, x{rs1}, x{rs2}")
            registers[rd] = arithmetic(name, left, right)
        elif kind == 1:
            name = rng.choice(IMMEDIATE)
            rd, rs1 = (rng.choice(REGISTERS) for _ in range(2))
            value = rng.randrange(32) if name in ("slli", "srli", "srai") else rng.randrange(-2048, 2048)
            code.append(f"    {name} x{rd}, x{rs1}, {value}")
            registers[rd] = immediate(name, registers[rs1], value)
        elif kind == 2:
            name = rng.choice(MEMORY)
            source = rng.choice(REGISTERS)
            width = 1 if name in ("sb", "lb", "lbu") else 2 if name in ("sh", "lh", "lhu") else 4
            offset = rng.choice((0, 0x100)) + rng.randrange(8) * 4 + rng.randrange(4 // width) * width
            address = 0x400 + offset
            code.append(f"    {name} x{source}, {offset}(x13)")
            if name[0] == "s":
                for byte in range(width):
                    memory[address + byte] = (registers[source] >> (byte * 8)) & 0xFF
            else:
                loaded = sum(memory.get(address + byte, 0) << (byte * 8) for byte in range(width))
                if name in ("lb", "lh") and loaded & (1 << (width * 8 - 1)):
                    loaded -= 1 << (width * 8)
                registers[source] = u32(loaded)
        else:
            name = rng.choice(BRANCH)
            rs1, rs2 = (rng.choice(REGISTERS) for _ in range(2))
            delta = rng.randrange(-16, 17)
            taken = branch_taken(name, registers[rs1], registers[rs2])
            code.extend((
                f"    {name} x{rs1}, x{rs2}, skip_{step}",
                f"    addi x11, x11, {delta}",
                f"skip_{step}:",
            ))
            if not taken:
                registers[11] = u32(registers[11] + delta)

    code.append("    li x14, 0x700")
    for index, register in enumerate(REGISTERS):
        code.append(f"    sw x{register}, {index * 4}(x14)")
    code.extend((
        "    li x15, 0x567",
        "    sw x15, 0x200(x0)",
        "done:",
        "    j done",
    ))
    stem = output_dir / f"case_{seed:02d}"
    stem.with_suffix(".S").write_text("\n".join(code) + "\n")
    stem.with_suffix(".expected").write_text(
        "".join(f"{registers[register]:08x}\n" for register in REGISTERS)
    )
    return stem



def create_corner_case(output_dir):
    """Exercise M edge values, load-use forwarding, and a repeating branch."""
    stem = output_dir / "corner"
    stem.with_suffix(".S").write_text(""".option norvc
.section .text.start
.globl _start
_start:
    li x13, 0x400
    li x5, 0x80000000
    li x6, -1
    div x7, x5, x6
    rem x8, x5, x6
    div x9, x5, x0
    rem x10, x5, x0
    sw x7, 0(x13)
    lw x11, 0(x13)
    add x12, x11, x8
    mulhu x6, x5, x6
    li x14, 0
    li x15, 5
loop:
    addi x14, x14, 1
    blt x14, x15, loop
    add x12, x12, x14
    beq x14, x15, finish
    li x12, 0
finish:
    li x16, 0x700
    sw x5, 0(x16)
    sw x6, 4(x16)
    sw x7, 8(x16)
    sw x8, 12(x16)
    sw x9, 16(x16)
    sw x10, 20(x16)
    sw x11, 24(x16)
    sw x12, 28(x16)
    li x16, 0x567
    sw x16, 0x200(x0)
done:
    j done
""")
    expected = (0x80000000, 0x7FFFFFFF, 0x80000000, 0,
                MASK, 0x80000000, 0x80000000, 0x80000005)
    stem.with_suffix(".expected").write_text(
        "".join(f"{value:08x}\n" for value in expected)
    )
    return stem

def run():
    root = Path(__file__).resolve().parents[1]
    output_dir = root / "build" / "generated"
    output_dir.mkdir(parents=True, exist_ok=True)
    compiler, objcopy, iverilog, vvp = sys.argv[1:5]
    sources = sorted((root / "src").glob("*.v"))
    subprocess.run(
        [iverilog, "-g2012", "-I", "src", "-s", "generated_tb",
         "-o", str(output_dir / "sim"), *map(str, sources), "tests/generated_tb.v"],
        cwd=root, check=True,
    )
    cases = [create_case(seed, output_dir) for seed in range(1, 17)]
    cases.append(create_corner_case(output_dir))
    for stem in cases:
        elf = stem.with_suffix(".elf")
        binary = stem.with_suffix(".bin")
        image = stem.with_suffix(".hex")
        subprocess.run(
            [compiler, "-march=rv32im", "-mabi=ilp32", "-nostdlib",
             "-ffreestanding", "-Wl,-T,tests/support/linker.ld",
             "-o", str(elf), str(stem.with_suffix(".S"))],
            cwd=root, check=True,
        )
        subprocess.run([objcopy, "-O", "binary", str(elf), str(binary)], cwd=root, check=True)
        data = binary.read_bytes()
        if len(data) > 4096:
            raise RuntimeError(f"{stem.name} exceeds instruction ROM")
        data += bytes((-len(data)) % 4)
        words = [int.from_bytes(data[i:i+4], "little") for i in range(0, len(data), 4)]
        words.extend([0x00000013] * (1024 - len(words)))
        image.write_text("".join(f"{word:08x}\n" for word in words))
        (output_dir / "current.hex").write_text(image.read_text())
        (output_dir / "current.expected").write_text(stem.with_suffix(".expected").read_text())
        subprocess.run([vvp, str(output_dir / "sim")], cwd=root, check=True)
    print("PASS: 16 generated and 1 corner RV32IM programs")


if __name__ == "__main__":
    run()
