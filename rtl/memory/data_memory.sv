module data_memory #(
    parameter integer WORD_COUNT = 256
) (
    input  logic        clk,
    input  logic        read_enable,
    input  logic        write_enable,

    input  logic [31:0] address,
    input  logic [31:0] write_data,

    output logic [31:0] read_data,
    output logic        access_ok
);

    logic [31:0] memory [0:WORD_COUNT-1];
    logic [31:0] word_index;
    logic        aligned_ok;
    logic        bounds_ok;

    assign word_index = address >> 2;
    assign aligned_ok = (address[1:0] == 2'b0);
    assign bounds_ok  = (word_index < WORD_COUNT);
    assign access_ok   = aligned_ok && bounds_ok;

    // Memory reads
    // Return zero when reading is disabled or invalid.
    always_comb begin
        if (read_enable && access_ok) begin
            read_data = memory[word_index];
        end
        else begin
            read_data = 32'b0;
        end
    end

    // Memory writes
    always_ff @(posedge clk) begin
        if (write_enable && access_ok) begin
            memory[word_index] <= write_data;
        end
    end

endmodule