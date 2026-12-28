module tb_pc;

//pc signals
logic rst;
logic [31:0] next_pc;
logic [31:0] curr_pc;
int errors = 0;

logic clk = 0;
always #5 clk = ~clk; //switch every 5 ns, 10 ns period

//Instantiate and wire device under testing
pc dut(
    .clk(clk),
    .rst(rst),
    .next_pc(next_pc),
    .curr_pc(curr_pc)
);

//drive rst and next pc for a cycle
task automatic drive(
    input logic rst_drive,
    input logic [31:0] next_pc_drive
);

rst = rst_drive;
next_pc = next_pc_drive;

@ (posedge clk);
#1; //settle
endtask

//Check curr_pc
task automatic check(
    input logic [31:0] curr_pc_check
);
if (curr_pc !== curr_pc_check) begin
        $display("FAIL: curr_pc = %h, expected curr_pc = %h", curr_pc, curr_pc_check);
        errors++;
    end
endtask

//Start checking
initial begin
    drive(1'b1, 32'hDEADBEEF); // rst on
    check(32'h0);

    drive(1'b0, 32'hDEADBEEF); // rst off
    check(32'hDEADBEEF);

    next_pc = 32'h00000020;   // change input, no clock
    #2;
    check(32'hDEADBEEF);      // still the old value
    drive(1'b0, 32'h00000020);
    check(32'h00000020);      // now it updates

    drive(1'b1, 32'h00000040);
    check(32'h0);    // reset wins even after running

    if (errors == 0) $display("ALL TESTS PASSED");
    else $display("%0d TEST(S) FAILED", errors);
    $finish;
end
endmodule
