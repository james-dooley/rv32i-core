module data_mem #(parameter int ADDR_WIDTH = 12)   // 12 bits = 4 KB
(

    input clk,
    input mem_wr,
    input mem_rd,

    /* verilator lint_off UNUSEDSIGNAL */
    input [31:0] data_addr, //module only uses data_addr[ADDR_WIDTH-1:0] due to memory
    /* verilator lint_on UNUSEDSIGNAL */

    input [31:0] write_data,
    input [2:0] funct3,

    output logic [31:0] read_data

);

//Memory Array
logic [31:0] data_memory [2**(ADDR_WIDTH-2)-1:0]; // create an array of 2^(ADDR_WIDTH-2) words of size 32

//Define the word index for more intuitiveity later on
logic [ADDR_WIDTH-3:0] word_index;
assign word_index = data_addr[ADDR_WIDTH-1:2];

//Word at data_addr
logic [31:0] mem_word;
assign mem_word = data_memory[word_index];

//Internal wires that carry a specific part of mem_word
logic [7:0] sel_byte;
logic [15:0] sel_half;


//Combinational read logic (loads)
always_comb begin
    case(data_addr[1:0])
        2'b00: sel_byte = mem_word[7:0];
        2'b01: sel_byte = mem_word[15:8];
        2'b10: sel_byte = mem_word[23:16];
        2'b11: sel_byte = mem_word[31:24];
    endcase

    case(data_addr[1])
        1'b0: sel_half = mem_word [15:0];
        1'b1: sel_half = mem_word [31:16];
    endcase

    if(mem_rd) begin
        case(funct3)
            3'b000: read_data = {{24{sel_byte[7]}}, sel_byte};  // signed extention
            3'b001: read_data = {{16{sel_half[15]}}, sel_half}; // signed extention
            3'b010: read_data = mem_word;
            3'b100: read_data = {24'b0, sel_byte};
            3'b101: read_data = {16'b0, sel_half};
            default: read_data = 32'b0;
        endcase
    end
    else read_data = 32'b0;
end

//Clocked write logic (stores)
always_ff @ (posedge clk) begin
    if (mem_wr) begin
        case(funct3)
            3'b000: begin // sb
                case(data_addr[1:0])
                    2'b00:  data_memory[word_index][7:0] <= write_data[7:0];
                    2'b01:  data_memory[word_index][15:8] <= write_data[7:0];
                    2'b10:  data_memory[word_index][23:16] <= write_data[7:0];
                    2'b11:  data_memory[word_index][31:24] <= write_data[7:0];
                endcase
            end

            3'b001: begin //sh
                case(data_addr[1])
                    1'b0: data_memory[word_index][15:0] <= write_data[15:0];
                    1'b1: data_memory[word_index][31:16] <= write_data[15:0];
                endcase
            end

            3'b010: data_memory[word_index] <= write_data; //sw

            default: ;
    endcase
    end
end

endmodule
