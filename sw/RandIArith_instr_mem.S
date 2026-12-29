# --- setup ---
addi  x1,  x0, 5        # x1  = 00000005
addi  x2,  x0, -3       # x2  = FFFFFFFD

# --- R-type ---
add   x3,  x1, x2       # x3  = 00000002
sub   x4,  x1, x2       # x4  = 00000008
and   x5,  x1, x2       # x5  = 00000005   (0101 & ...1101)
or    x6,  x1, x2       # x6  = FFFFFFFD   (0101 | ...1101)
xor   x7,  x1, x2       # x7  = FFFFFFF8   (0101 ^ ...1101)
sll   x8,  x1, x1       # x8  = 000000A0   (5 << 5 = 160)
srl   x9,  x2, x1       # x9  = 07FFFFFF   (zeros shift in)
sra   x10, x2, x1       # x10 = FFFFFFFF   (sign shifts in: -3 >> 5 = -1)
slt   x11, x2, x1       # x11 = 00000001   (-3 < 5 signed)
sltu  x12, x2, x1       # x12 = 00000000   (0xFFFFFFFD < 5 unsigned? no)

# --- I-type arithmetic ---
addi  x13, x1, -10      # x13 = FFFFFFFB   (-5)
andi  x14, x2, 0xFF     # x14 = 000000FD
ori   x15, x1, 0x100    # x15 = 00000105
xori  x16, x2, -1       # x16 = 00000002   (xori with -1 = bitwise NOT)
slli  x17, x1, 3        # x17 = 00000028   (5 << 3 = 40)
srli  x18, x2, 28       # x18 = 0000000F
srai  x19, x2, 1        # x19 = FFFFFFFE   (-3 >> 1 = -2, rounds toward -inf)
slti  x20, x2, 0        # x20 = 00000001   (-3 < 0 signed)
sltiu x21, x1, -1       # x21 = 00000001   (imm sign-extends to 0xFFFFFFFF; 5 < that unsigned)
slti  x22, x1, -1       # x22 = 00000000   (same operands signed: 5 < -1? no)

# --- x0 stays zero ---
addi  x0,  x0, 7        # x0  = 00000000

