module registerfile(
    input clk,
    input write_en,
    input [4:0] rd_addr,
    input [4:0] rs1_addr,
    input [4:0] rs2_addr,
    input [31:0] rd_data,
    output logic [31:0] rs1_data,
    output logic [31:0] rs2_data

);

//Register Array
logic [31:0] registers [31:0]; // create an array of 32 registers of size 32

//COMBINATIONAL LOGIC (send info to ALU)
assign rs1_data = (rs1_addr == 5'b0) ? 32'b0 : registers[rs1_addr];
assign rs2_data = (rs2_addr == 5'b0) ? 32'b0 : registers[rs2_addr];

//SEQUENTIAL LOGIC (info coming back from ALU)
always_ff @ (posedge clk) begin
    if (write_en && (rd_addr !== 5'b0)) begin
        registers[rd_addr] <= rd_data;
    end
end
endmodule
