module tb_imm_gen;

// Define the custom type
typedef enum logic [2:0] {
   imm_I,   //immediate
   imm_S,   //store 
   imm_B,   //branch
   imm_U,   //upper imm
   imm_J    //jump
} format_t;

//Imm_gen signals

logic [31:0] instr;
logic [2:0] format;
logic [31:0] imm;
int errors = 0;

//Instantiate and wire device under testing

imm_gen dut(
    .instr(instr),
    .format(format),
    .imm(imm)
);

//checker function derived from assembly code
task automatic check(
    input logic [2:0] format_check,
    input logic [31:0] instr_check,
    input logic [31:0] imm_check
);

instr = instr_check;
format = format_check;
#1;

if (imm !== imm_check) begin
    $display("FAIL: instr = %h, format = %b, imm = %h -> expected = %h",
                            instr_check, format_check, imm, imm_check);
    errors++;
end
endtask

initial begin
    //negative checks
    check(imm_I, 32'hffb00093, 32'hFFFFFFFB); //addi x1, x0, -5
    check(imm_S, 32'hfe20ac23, 32'hFFFFFFF8); //sw   x2, -8(x1)
    check(imm_B, 32'hfe2088e3, 32'hFFFFFFF0); //beq  x1, x2, .-16
    check(imm_J, 32'h801ff06f, 32'hFFFFF800); //jal  x0, .-2048

    //positive checks 
    check(imm_I, 32'h00500093, 32'h00000005); // addi x1, x0, 5
    check(imm_S, 32'h0020a423, 32'h00000008); // sw   x2, 8(x1)
    check(imm_B, 32'h00208863, 32'h00000010); // beq  x1, x2, .+16
    check(imm_U, 32'h123451b7, 32'h12345000); //lui  x3, 0x12345 
    check(imm_J, 32'h0010006f, 32'h00000800); // jal  x0, .+2048

    if (errors == 0) $display("ALL TESTS PASSED");
    else $display("%0d TEST(S) FAILED", errors);
    $finish;
end
endmodule
