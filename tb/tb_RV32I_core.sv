module tb_RV32I_core;

//signals
logic clk = 0;
always #5 clk = ~clk; //5 ns switch, 10 ns period
int errors = 0;
logic rst;

RV32I_core #(.INSTR_MEM_FILE("sw/RandIArith_instr_mem.hex")) dut(
    .clk(clk),
    .rst(rst)
);

//Check Reg value
task automatic check (
    input logic [4:0] RegNum,
    input logic [31:0] expected_data
);

if(dut.RegisterFile.registers[RegNum] !== expected_data) begin
    $display("FAIL: x%0d = %h, expected = %h", RegNum, dut.RegisterFile.registers[RegNum], expected_data);
    errors++;
end
endtask

initial begin
    rst = 1;
    @(posedge clk);
    #1;
    rst = 0;

    repeat (23) @(posedge clk);
    #1;

    check(5'd0,  32'h00000000);  // addi x0 ignored
    check(5'd1,  32'h00000005);  // addi
    check(5'd2,  32'hFFFFFFFD);  // addi -3
    check(5'd3,  32'h00000002);  // add
    check(5'd4,  32'h00000008);  // sub
    check(5'd5,  32'h00000005);  // and
    check(5'd6,  32'hFFFFFFFD);  // or
    check(5'd7,  32'hFFFFFFF8);  // xor
    check(5'd8,  32'h000000A0);  // sll
    check(5'd9,  32'h07FFFFFF);  // srl
    check(5'd10, 32'hFFFFFFFF);  // sra
    check(5'd11, 32'h00000001);  // slt
    check(5'd12, 32'h00000000);  // sltu
    check(5'd13, 32'hFFFFFFFB);  // addi -10
    check(5'd14, 32'h000000FD);  // andi
    check(5'd15, 32'h00000105);  // ori
    check(5'd16, 32'h00000002);  // xori -1
    check(5'd17, 32'h00000028);  // slli
    check(5'd18, 32'h0000000F);  // srli
    check(5'd19, 32'hFFFFFFFE);  // srai
    check(5'd20, 32'h00000001);  // slti
    check(5'd21, 32'h00000001);  // sltiu
    check(5'd22, 32'h00000000);  // slti

    if (errors == 0) $display("ALL TESTS PASSED");
    else $display("%0d TEST(S) FAILED", errors);
    $finish;
end
endmodule
