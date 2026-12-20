import sys

OPCODES = {
    "ADD": 0b0000, "SUB": 0b0001, "AND": 0b0010, "OR":  0b0011,
    "MUL": 0b0100, "XOR": 0b0101, "NOT": 0b0110, "SHR": 0b0111,
    "SHL": 0b1000, "LDI": 0b1001, "JMP": 0b1010, "JZ":  0b1011,
    "JNZ": 0b1100, "LOAD": 0b1101, "STORE": 0b1110, "NOP": 0b1111,
    "CALL": 0b1111, "RET": 0b1111
}

R_TYPE_3OP = {"ADD", "SUB", "AND", "OR", "MUL", "XOR", "SHR", "SHL"}
JUMPS      = {"JMP", "JZ", "JNZ"}


def parse_reg(token: str) -> int:
    """Convert 'R0'..'R7' into integer 0..7."""
    token = token.upper()
    if not token.startswith("R") or not token[1:].isdigit():
        raise ValueError(f"Invalid register name: {token}")
    reg_num = int(token[1:])
    if not (0 <= reg_num <= 7):
        raise ValueError(f"Register out of range (R0-R7): {token}")
    return reg_num


def parse_imm(token: str, labels: dict) -> int:
    """Resolve either a label name or an integer literal (decimal or 0x hex)."""
    key = token.upper()
    if key in labels:
        return labels[key]
    return int(token, 0) & 0xFF  # int(..., 0) supports both '20' and '0x14'


def assemble(input_asm: str, output_hex: str) -> None:
    with open(input_asm, "r") as f:
        raw_lines = f.readlines()

    labels = {}
    cleaned_instructions = []  # List of (line_num, instruction_text)

    for line_num, raw in enumerate(raw_lines, start=1):
        # Remove ';' comments and surrounding whitespace
        line = raw.split(";")[0].strip()
        if not line:
            continue

        # Handle 'LABEL:' (standalone or inline like 'LOOP: ADD R1, R2, R3')
        if ":" in line:
            label_part, rest = line.split(":", 1)
            label_name = label_part.strip().upper()
            if label_name in labels:
                raise ValueError(f"Line {line_num}: Duplicate label '{label_name}'")
            labels[label_name] = len(cleaned_instructions)
            line = rest.strip()
            if not line:
                continue  # Standalone label on its own line

        cleaned_instructions.append((line_num, line))

    hex_words = []

    for line_num, instr_text in cleaned_instructions:
        # Replace commas and memory brackets with spaces so .split() tokenizes cleanly
        tokens = (
            instr_text.replace(",", " ")
            .replace("[", " ")
            .replace("]", " ")
            .split()
        )
        mnemonic = tokens[0].upper()

        if mnemonic not in OPCODES:
            raise ValueError(f"Line {line_num}: Unknown instruction '{mnemonic}'")

        op = OPCODES[mnemonic]

        try:
            if mnemonic in R_TYPE_3OP:
                # Format: ADD rd, rs1, rs2
                rd  = parse_reg(tokens[1])
                rs1 = parse_reg(tokens[2])
                rs2 = parse_reg(tokens[3])
                word = (op << 12) | (rd << 9) | (rs1 << 6) | (rs2 << 3)

            elif mnemonic == "NOT":
                # Format: NOT rd, rs1
                rd  = parse_reg(tokens[1])
                rs1 = parse_reg(tokens[2])
                word = (op << 12) | (rd << 9) | (rs1 << 6)

            elif mnemonic == "LDI":
                # Format: LDI rd, imm
                rd  = parse_reg(tokens[1])
                imm = parse_imm(tokens[2], labels)
                word = (op << 12) | (rd << 9) | imm

            elif mnemonic in JUMPS:
                # Format: JMP target / JZ target / JNZ target
                target = parse_imm(tokens[1], labels)
                word = (op << 12) | target

            elif mnemonic == "LOAD":
                # Format: LOAD rd, [rs1]
                rd  = parse_reg(tokens[1])
                rs1 = parse_reg(tokens[2])
                word = (op << 12) | (rd << 9) | (rs1 << 6)

            elif mnemonic == "STORE":
                # Format: STORE [rs1], rs2
                rs1 = parse_reg(tokens[1])
                rs2 = parse_reg(tokens[2])
                word = (op << 12) | (rs1 << 6) | (rs2 << 3)

            elif mnemonic == "CALL":
                # Format: CALL target (bits [15:12] = 1111, bit 11 = 0)
                target = parse_imm(tokens[1], labels)
                word = (op << 12) | target

            elif mnemonic == "RET":
                # Format: RET (bits [15:12] = 1111, bit 11 = 1)
                word = (op << 12) | (1 << 11)

            elif mnemonic == "NOP":
                word = op << 12 |  (1 << 10)

        except IndexError:
            raise ValueError(f"Line {line_num}: Missing operands for '{instr_text}'")

        hex_words.append(f"{word:04x}")

    with open(output_hex, "w") as out:
        for hw in hex_words:
            out.write(hw + "\n")

    print(f"Assembled {len(hex_words)} instructions -> '{output_hex}'")
    if labels:
        print(f"Labels resolved: {labels}")


if __name__ == "__main__":
    asm_file = sys.argv[1] if len(sys.argv) > 1 else "test.asm"
    hex_file = sys.argv[2] if len(sys.argv) > 2 else "program.hex"
    assemble(asm_file, hex_file)
