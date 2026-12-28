// 4KB SIZE

module instr_mem #( parameter string INSTR_MEM_FILE = "sw/instr_mem_src.hex")
( 
    /* verilator lint_off UNUSEDSIGNAL */
    input [31:0] instr_addr,
    /* verilator lint_on UNUSEDSIGNAL */
    output logic [31:0] instr
);

//Memory Array
logic [31:0] instruction_memory [1023:0]; // create an array of 1024 words of size 32 bits

//Load instructions into memory
initial begin
    $readmemh(INSTR_MEM_FILE, instruction_memory);
end

always_comb begin
    instr = instruction_memory[instr_addr[11:2]];
end
endmodule
