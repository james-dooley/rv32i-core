package core_pkg;

    typedef enum logic [3:0] {
        ALU_ADD,
        ALU_SUB,
        ALU_AND,
        ALU_OR,
        ALU_XOR,
        ALU_SLL,
        ALU_SRL,
        ALU_SRA,
        ALU_SLT,
        ALU_SLTU
    } alu_op_t;

    typedef enum logic [2:0] {
        IMM_I,   //immediate
        IMM_S,   //store 
        IMM_B,   //branch
        IMM_U,   //upper imm
        IMM_J    //jump
    } imm_format_t;

endpackage
