module immediate_generator (
    input  logic [31:0] instruction,
    output logic [31:0] immediate
);

    // Extract and sign-extend the I-type immediate
    // The I-type immediate is located in bits [31:20] of the instruction.
    // Original sign bit (31) is replicated 20 times to fill the upper bits.
    assign immediate = {{20{instruction[31]}}, instruction[31:20]};
endmodule