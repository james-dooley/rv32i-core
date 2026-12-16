module tb_alu;

// Define the custom type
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

//ALU signals
logic [31:0] a, b, out;
logic [3:0] alu_op;
int errors = 0;

alu dut(
    .a(a), 
    .b(b), 
    .alu_op(alu_op), 
    .out(out)
);

//resuable checker
task automatic check(
    input logic [31:0] a_in, b_in,
    input logic [3:0] op,
    input logic [31:0] expected
);

a = a_in; b = b_in; alu_op = op;
#1; //settle

if (out !== expected) begin
    $display("FAIL: a=%h b=%h op=%0d -> out=%h, expected %h",
               a_in, b_in, op, out, expected);
    errors++ ;
end
endtask

//Actual testing
initial begin
    //ADD
    check(32'd5, 32'd3, ALU_ADD, 32'd8); //sanity check
    check(32'hFF_FF_FF_FF, 32'h1, ALU_ADD, 32'h0); //overflow

    //SUB
    check(32'd10, 32'd5, ALU_SUB, 32'd5); //sanity check
    check(32'd4, 32'd5, ALU_SUB, 32'hFF_FF_FF_FF);//unsigned borrow

    //AND
    check(32'h0, 32'h0, ALU_AND, 32'h0); //all 0s
    check(32'hFF_FF_FF_FF, 32'hFF_FF_FF_FF, ALU_AND, 32'hFF_FF_FF_FF); //all 1s
    check(32'hAA_AA_AA_AA, 32'h55_55_55_55, ALU_AND, 32'h0); //alternating 0s and 1s

    //OR
    check(32'h0, 32'h0, ALU_OR, 32'h0); //all 0s
    check(32'hFF_FF_FF_FF, 32'hFF_FF_FF_FF, ALU_OR, 32'hFF_FF_FF_FF); //all 1s
    check(32'hAA_AA_AA_AA, 32'h55_55_55_55, ALU_OR, 32'hFF_FF_FF_FF); //alternating 0s and 1s

    //XOR
    check(32'h0, 32'h0, ALU_XOR, 32'h0); //all 0s
    check(32'hFF_FF_FF_FF, 32'hFF_FF_FF_FF, ALU_XOR, 32'h0); //all 1s
    check(32'hAA_AA_AA_AA, 32'h55_55_55_55, ALU_XOR, 32'hFF_FF_FF_FF); //alternating 0s and 1s

    //SHIFT LEFT
    check(32'h00_10_00_00, 32'h00_00_00_01, ALU_SLL, 32'h00_20_00_00); // sanity check
    check(32'h00_00_00_10, 32'h11_11_11_03, ALU_SLL, 32'h00_00_00_80); // check that only bottom 5 bits matter

    //SHIFT RIGHT
    check(32'h00_F0_00_00, 32'h00_00_00_01, ALU_SRL, 32'h00_78_00_00); // sanity check
    check(32'h00_00_00_10, 32'h11_11_11_03, ALU_SRL, 32'h00_00_00_02); // check that only bottom 5 bits matter
    check(32'h80_10_00_00, 32'h00_00_00_01, ALU_SRL, 32'h40_08_00_00); // SRL must fill with 0, not sign bit

    //SHIFT RIGHT ARITHMETIC
    check(32'h80_10_00_00, 32'h00_00_00_01, ALU_SRA, 32'hC0_08_00_00); // sanity check
    check(32'h80_10_00_00, 32'h11_11_11_01, ALU_SRA, 32'hC0_08_00_00); // check that only bottom 5 bits matter

    //SET LESS THAN SIGNED
    check(32'h80_00_00_00, 32'h00_00_00_01, ALU_SLT, 32'h1); // sanity check
    check(32'h00_00_00_01, 32'h80_00_00_00, ALU_SLT, 32'h0);
    check(32'd7, 32'd7, ALU_SLT, 32'h0); // equal

    //SET LESS THAN UNSIGNED
    check(32'h80_00_00_00, 32'h00_00_00_01, ALU_SLTU, 32'h0); // sanity check
    check(32'h00_00_00_01, 32'h80_00_00_00, ALU_SLTU, 32'h1);
    check(32'd7, 32'd7, ALU_SLTU, 32'h0); // equal

    //DEFAULT
    check(32'hFF_FF_FF_FF, 32'hFF_FF_FF_FF, 4'hF, 32'h0); //should be 0 no matter what
    check(32'h0, 32'h0, 4'hF, 32'h0);

    if (errors == 0) $display("ALL TESTS PASSED");
    else $display("%0d TEST(S) FAILED", errors);
    $finish;
end
endmodule
