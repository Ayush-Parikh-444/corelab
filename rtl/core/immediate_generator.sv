module immediate_generator (
    input  logic [31:0] instruction,
    output logic [31:0] immediate
);
    logic [6:0] opcode;
    logic [31:0] imm_i;
    logic [31:0] imm_s;

    assign opcode = instruction[6:0];

    // Extract and sign-extend the I-type immediate
    // The I-type immediate is located in bits [31:20] of the instruction.
    // Original sign bit (31) is replicated 20 times to fill the upper bits.
    assign imm_i = {{20{instruction[31]}}, instruction[31:20]};

    // Extract and sign-extend the S-type immediate
    // The S-type immediate is split between bits [31:25] and [11:7] of the instruction.
    // Original sign bit (31) is replicated 20 times to fill the upper bits.
    assign imm_s = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};

    always_comb begin
        case (opcode)
            7'b0010011,
            7'b0000011: begin // I-type instructions
                immediate = imm_i;
            end
            7'b0100011: begin // S-type instructions
                immediate = imm_s;
            end
            default: begin
                immediate = 32'b0; // Default case for unsupported opcodes
            end
        endcase
    end
endmodule