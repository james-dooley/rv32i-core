module tb_instr_mem;

//instr_mem signals
logic [31:0] instr_addr;
logic [31:0] instr;
int errors = 0;

//Instantiate dut
instr_mem dut(
    .instr_addr(instr_addr),
    .instr(instr)
);

//Assign an instruction address and see if correct data is there
task automatic check(
    input [31:0] instr_addr_check,
    input [31:0] instr_check
);

instr_addr = instr_addr_check;
#1;

if (instr !== instr_check) begin
    $display("FAIL: instr = %h, expected = %h", instr, instr_check);
    errors++;
end
endtask

initial begin
    //Sanity checks
    check(32'h0, 32'hDEADBEEF);
    check(32'h4, 32'h00500093);
    check(32'h8, 32'h12345678);

    //Ensure only instr_addr[11:2] affect memory location
    check(32'h1234_0009,32'h12345678);

    if (errors == 0) $display("ALL TESTS PASSED");
    else $display("%0d TEST(S) FAILED", errors);
    $finish;


end
endmodule


