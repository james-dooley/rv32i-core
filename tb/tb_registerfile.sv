module tb_registerfile;
//Regfile signals

logic clk = 0;
always #5 clk = ~clk; //switch every 5 ns, 10 ns period

logic write_en;
logic [4:0] rd_addr;
logic [4:0] rs1_addr;
logic [4:0] rs2_addr;
logic [31:0] rd_data;
logic [31:0] rs1_data;
logic [31:0] rs2_data;

int errors = 0;

//Instanitaite device under testing

registerfile dut (
    .clk(clk),
    .write_en(write_en),
    .rd_addr(rd_addr),
    .rs1_addr(rs1_addr),
    .rs2_addr(rs2_addr),
    .rd_data(rd_data),
    .rs1_data(rs1_data),
    .rs2_data(rs2_data)   
);

//Write to rd
task automatic write_reg(
    input logic [4:0] destination_addr,
    input logic [31:0] destination_data,
    input logic wr_en
);
write_en = wr_en; //start writing

rd_addr = destination_addr;
rd_data = destination_data;
@ (posedge clk)// wait for posedge of clk so the regfile gets the data

#1; //settle
write_en = 0; //stop writing
endtask

//check if write wrote
task automatic check_reg(
    input logic [4:0]  addr,
    input logic [31:0] expected
);
    rs1_addr = addr;
    rs2_addr = addr;
    #1;  //settle

    if (rs1_data !== expected) begin
        $display("FAIL: rs1 read x%0d -> %h, expected %h", addr, rs1_data, expected);
        errors++;
    end
    if (rs2_data !== expected) begin
        $display("FAIL: rs2 read x%0d -> %h, expected %h", addr, rs2_data, expected);
        errors++;
    end
endtask

initial begin
    //X0 holds 0
    write_reg(5'd0, 32'd1, 1'b1); //Attempt to write to x0
    check_reg(5'd0, 32'd0);// x0 should output 0

    //X10 holds 1
    write_reg(5'd10, 32'd1, 1'b1);
    check_reg(5'd10, 32'd1);

    //X10 still holds 1
    write_reg(5'd10, 32'd2, 1'b0);
    check_reg(5'd10, 32'd1);

    //X10 overwrite to DEADBEEF
    write_reg(5'd10, 32'hDEADBEEF, 1'b1);
    check_reg(5'd10, 32'hDEADBEEF);


    // Write a unique value to every register
    for (int i = 0; i < 32; i++)
        write_reg(i[4:0], 32'hDEAFBEEF + i, 1'b1);

    // Read them all back; x0 must still be 0
    for (int i = 0; i < 32; i++)
        check_reg(i[4:0], (i == 0) ? 32'h0 : 32'hDEAFBEEF + i);

    if (errors == 0) $display("ALL TESTS PASSED");
    else $display("%0d TEST(S) FAILED", errors);
    $finish;
end
endmodule
