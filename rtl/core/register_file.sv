module register_file (
    input  logic        clk,
    input  logic        reset,

    input  logic [4:0]  rs1_addr,
    input  logic [4:0]  rs2_addr,
    input  logic [4:0]  rd_addr,

    input  logic [31:0] write_data,
    input  logic        write_enable,

    output logic [31:0] rs1_data,
    output logic [31:0] rs2_data
);

    logic [31:0] registers [0:31];

    // Synchronous writes and reset
    always_ff @(posedge clk) begin
        if (reset) begin
            for (int i = 0; i < 32; i++) begin
                registers[i] <= 32'b0;
            end
        end
        else begin
            // Ensure x0 cannot be modified.
            if (write_enable && rd_addr != 5'b0) begin
                registers[rd_addr] <= write_data;
            end
        end
    end

    // Ensure reading x0 always returns zero.
    assign rs1_data = (rs1_addr == 5'b0) ? 32'b0 : registers[rs1_addr];
    assign rs2_data = (rs2_addr == 5'b0) ? 32'b0 : registers[rs2_addr];

endmodule