#imm_I test
addi x1, x0, -5

#imm_S test
sw   x2, -8(x1)

#imm_B test
beq  x1, x2, .-16

#imm_U test
lui  x3, 0x12345  

#imm_J test
jal  x0, .-2048

addi x1, x0, 5          # I, positive
sw   x2, 8(x1)          # S, positive
beq  x1, x2, .+16       # B, positive (forward branch)
jal  x0, .+2048         # J, positive (forward jump)
