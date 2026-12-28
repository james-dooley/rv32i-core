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

    typedef enum logic  {
        RS2,   
        IMM  
    } alu_b_src_t; //for control unit

    //Opcodes for control unit
    localparam logic [6:0] OP_R =         7'b0110011;
    localparam logic [6:0] OP_IMM_ARITH = 7'b0010011;

endpackage
