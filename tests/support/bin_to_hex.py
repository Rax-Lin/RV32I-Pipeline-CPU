from pathlib import Path
import sys

source = Path(sys.argv[1]).read_bytes()
if len(source) % 4:
    source += bytes(4 - len(source) % 4)
words = [int.from_bytes(source[i:i + 4], "little") for i in range(0, len(source), 4)]
if len(words) > 1024:
    raise SystemExit("program exceeds 1024-word instruction ROM")
words.extend([0x00000013] * (1024 - len(words)))
Path(sys.argv[2]).write_text("".join(f"{word:08x}\n" for word in words))
