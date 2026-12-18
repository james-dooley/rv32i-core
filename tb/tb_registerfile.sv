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
task automatic check_read(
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
