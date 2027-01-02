module tb_data_mem();

//internal signals
logic clk = 0;
always #5 clk = ~clk;
int errors = 0;

logic mem_wr;
logic mem_rd;

logic [31:0] data_addr; //module only uses data_addr[ADDR_WIDTH-1:0] due to memory

logic [31:0] write_data;
logic [2:0] funct3;

logic [31:0] read_data;


localparam logic [2:0] LB = 3'b000, LH = 3'b001, LW = 3'b010,
                       LBU = 3'b100, LHU = 3'b101;

localparam logic [2:0] SB = 3'b000, SH = 3'b001, SW = 3'b010;

data_mem dut (
    .clk(clk),
    .mem_wr(mem_wr),
    .mem_rd(mem_rd),
    /* verilator lint_off UNUSEDSIGNAL */
    .data_addr(data_addr), //module only uses data_addr[ADDR_WIDTH-1:0] due to memory
    /* verilator lint_on UNUSEDSIGNAL */
    .write_data(write_data),
    .funct3(funct3),
    .read_data(read_data)
);

//Store function
task automatic store(
    input logic mem_wr_store,
    input logic [2:0] funct3_store,
    input logic [31:0] data_addr_store,
    input logic [31:0] write_data_store
);

mem_wr = mem_wr_store;
funct3 = funct3_store;
data_addr = data_addr_store;
write_data = write_data_store;

@ (posedge clk); // write happens here
#1; // settle
mem_wr = 0; // ensure nothing else gets written
endtask

//Load function, check that the stores actually stored and the load actually loads
task automatic load(
    input logic mem_rd_load,
    input logic [2:0] funct3_load,
    input logic [31:0] data_addr_load,
    input logic [31:0] read_data_load
);

mem_rd =  mem_rd_load;
funct3 = funct3_load;
data_addr = data_addr_load;
#1;

if ( read_data !== read_data_load ) begin
    $display("FAIL: read_data @ %h = %h, expected = %h (funct3 = %b)", data_addr, read_data, read_data_load, funct3);
    errors++;
end
endtask

// Run writes and reads
initial begin
    mem_wr = 0;
    mem_rd = 0;

    // Nothing should store
    store(1'b0, SW, 32'h100, 32'hDEADBEEF); 
    load(1'b1, LW, 32'h100, 32'b0); 

    // Store and check a word
    store(1'b1, SW, 32'h100, 32'hDEADBEEF); 
    load(1'b1, LW, 32'h100, 32'hDEADBEEF);

    // Check uppper and lower bytes, as well as sign extention
    load(1'b1, LH, 32'h100, 32'hFFFFBEEF);
    load(1'b1, LHU, 32'h100, 32'h0000BEEF);
    load(1, LH,  32'h102, 32'hFFFFDEAD);
    load(1, LHU, 32'h102, 32'h0000DEAD);

    // Check difference byte lanes on the word @ 0x100
    load(1, LB, 32'h100, 32'hFFFFFFEF);
    load(1, LBU, 32'h100,32'h000000EF);
    load(1, LBU, 32'h101, 32'h000000BE);
    load(1, LBU, 32'h102, 32'h000000AD);
    load(1, LBU, 32'h103, 32'h000000DE);
    load(1, LB,  32'h103, 32'hFFFFFFDE);

    // Store a halfword and check
    store(1, SH, 32'h200, 32'hAABBCCDD);
    load(1, LW, 32'h200, 32'h0000CCDD);
    load(1, LHU, 32'h200, 32'h0000CCDD);

    // Store a byte and check
    store(1, SB, 32'h300, 32'hABCDABCD);
    load(1, LB, 32'h300, 32'hFFFFFFCD);


    // sb into the middle of an existing word: other bytes must survive
    store(1, SB, 32'h101, 32'h00000011);
    load(1, LW,  32'h100, 32'hDEAD11EF);

    // sh into the upper half: lower half must survive
    store(1, SH, 32'h102, 32'h00002222);
    load(1, LW,  32'h100, 32'h222211EF);

    // Positive sign extension: top bit 0, so it fills with 0s
    store(1, SB, 32'h400, 32'h0000007F);
    load(1, LB,  32'h400, 32'h0000007F);

    // mem_rd = 0: read_data must be 0 even though memory holds data
    load(0, LW,  32'h100, 32'h00000000);

    if (errors == 0) $display("ALL TESTS PASSED");
    else $display("%0d TEST(S) FAILED", errors);
    $finish;
end
endmodule
