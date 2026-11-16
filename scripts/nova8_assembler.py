
import sys
import re
from pathlib import Path

REGISTERS = {
    f"R{i}": i for i in range(8)
}

OPCODES = {
    "NOP": 0x0,
    "ADD": 0x1,
    "SUB": 0x2,
    "AND": 0x3,
    "OR": 0x4,
    "XOR": 0x5,
    "NOT": 0x6,
    "LDI": 0x7,
    "LOAD": 0x8,
    "STORE": 0x9,
    "MOV": 0xA,
    "JMP": 0xB,
    "JZ": 0xC,
    "CMP": 0xD,
    "HALT": 0xF,
}


def parse_number(value):
    value = value.strip()

    try:
        if value.lower().startswith("0x"):
            return int(value, 16)
        return int(value, 10)
    except ValueError:
        raise ValueError(f"Invalid number: {value}")


def parse_register(value):
    value = value.strip().upper()

    if value not in REGISTERS:
        raise ValueError(f"Invalid register: {value}")

    return REGISTERS[value]


def parse_target(value, labels):
    value = value.strip()
    label = value.upper()

    if label in labels:
        return labels[label]

    return parse_number(value)


def encode_instruction(line, labels):
    parts = line.replace(",", " ").split()

    if not parts:
        return None

    mnemonic = parts[0].upper()
    args = parts[1:]

    if mnemonic not in OPCODES:
        raise ValueError(f"Unknown instruction: {mnemonic}")

    opcode = OPCODES[mnemonic]

    if mnemonic in ("NOP", "HALT"):
        if args:
            raise ValueError(f"{mnemonic} takes no operands")
        return opcode << 12

    if mnemonic in ("ADD", "SUB", "AND", "OR", "XOR", "CMP"):
        if len(args) != 3:
            raise ValueError(f"{mnemonic} requires RD, RS, RT")

        rd = parse_register(args[0])
        rs = parse_register(args[1])
        rt = parse_register(args[2])

        return (
            (opcode << 12)
            | (rd << 9)
            | (rs << 6)
            | (rt << 3)
        )

    if mnemonic == "NOT":
        if len(args) != 2:
            raise ValueError("NOT requires RD, RS")

        rd = parse_register(args[0])
        rs = parse_register(args[1])

        return (
            (opcode << 12)
            | (rd << 9)
            | (rs << 6)
        )

    if mnemonic == "LDI":
        if len(args) != 2:
            raise ValueError("LDI requires RD, IMMEDIATE")

        rd = parse_register(args[0])
        immediate = parse_number(args[1])

        if not 0 <= immediate <= 255:
            raise ValueError("LDI immediate must be between 0 and 255")

        return (opcode << 12) | (rd << 9) | immediate

    if mnemonic in ("LOAD", "STORE"):
        if len(args) != 2:
            raise ValueError(f"{mnemonic} requires REGISTER, ADDRESS")

        register = parse_register(args[0])
        address = parse_number(args[1])

        if not 0 <= address <= 255:
            raise ValueError("Memory address must be between 0 and 255")

        return (opcode << 12) | (register << 9) | address

    if mnemonic == "MOV":
        if len(args) != 2:
            raise ValueError("MOV requires RD, RS")

        rd = parse_register(args[0])
        rs = parse_register(args[1])

        return (
            (opcode << 12)
            | (rd << 9)
            | (rs << 6)
        )

    if mnemonic in ("JMP", "JZ"):
        if len(args) != 1:
            raise ValueError(f"{mnemonic} requires TARGET")

        target = parse_target(args[0], labels)

        if not 0 <= target <= 255:
            raise ValueError("Jump target must be between 0 and 255")

        return (opcode << 12) | target

    raise ValueError(f"Unsupported instruction: {mnemonic}")


def assemble(source_path, output_path):
    source = Path(source_path)
    output = Path(output_path)

    if not source.exists():
        raise FileNotFoundError(f"Source file not found: {source}")

    labels = {}
    instructions = []
    instruction_address = 0

    # PASS 1: Find labels and instruction addresses
    for line_number, original_line in enumerate(
        source.read_text().splitlines(), start=1
    ):
        line = original_line.split(";")[0].strip()

        if not line:
            continue

        match = re.match(
            r"^([A-Za-z_][A-Za-z0-9_]*):(?:\s*(.*))?$",
            line
        )

        if match:
            label = match.group(1).upper()
            line = (match.group(2) or "").strip()

            if label in labels:
                raise ValueError(
                    f"Line {line_number}: Duplicate label: {label}"
                )

            labels[label] = instruction_address

            if not line:
                continue

        instructions.append((line_number, line))
        instruction_address += 1

    if instruction_address > 256:
        raise ValueError("Program exceeds 256 instruction locations")

    # PASS 2: Encode instructions and resolve labels
    machine_code = []

    for line_number, line in instructions:
        try:
            instruction = encode_instruction(line, labels)

            if instruction is not None:
                machine_code.append(instruction)

        except ValueError as error:
            raise ValueError(
                f"Line {line_number}: {error}"
            ) from error

    output.parent.mkdir(parents=True, exist_ok=True)

    output.write_text(
        "".join(f"{word:04X}\n" for word in machine_code)
    )

    print("================================")
    print(" NOVA-8 ASSEMBLER")
    print("================================")
    print(f"Source: {source}")
    print(f"Output: {output}")
    print(f"Instructions assembled: {len(machine_code)}")
    print(f"Labels found: {len(labels)}")
    print("ASSEMBLY SUCCESSFUL!")
    print("================================")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        print(
            "Usage: python nova8_assembler.py "
            "<source.asm> <output.hex>"
        )
        sys.exit(1)

    try:
        assemble(sys.argv[1], sys.argv[2])
    except (ValueError, FileNotFoundError) as error:
        print(f"ASSEMBLY ERROR: {error}")
        sys.exit(1)
