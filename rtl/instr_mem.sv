module instr_mem 
#( parameter string INSTR_MEM_FILE = "sw/instr_mem_src.hex",
parameter int INSTR_ADDR_WIDTH = 12) // 4KB memory
( 
    /* verilator lint_off UNUSEDSIGNAL */
    input [31:0] instr_addr,
    /* verilator lint_on UNUSEDSIGNAL */
    output logic [31:0] instr
);

//Memory Array
logic [31:0] instruction_memory [2**(INSTR_ADDR_WIDTH-2)-1:0]; // create an array of 2^(INSTR_ADDR_WIDTH-2) words of size 32

//Load instructions into memory
initial begin
    $readmemh(INSTR_MEM_FILE, instruction_memory);
end

always_comb begin
    instr = instruction_memory[instr_addr[INSTR_ADDR_WIDTH-1:2]];
end
endmodule
