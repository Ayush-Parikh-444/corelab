module decoder (
    input  logic [31:0] instruction,

    output logic [4:0]  rs1_addr,
    output logic [4:0]  rs2_addr,
    output logic [4:0]  rd_addr,

    output logic [3:0]  alu_op,
    output logic        use_imm,
    output logic        reg_write,
    output logic        valid,
    output logic        mem_read,
    output logic        mem_write
);

    logic [6:0] opcode;
    logic [2:0] funct3;
    logic [6:0] funct7;

    assign opcode   = instruction[6:0];
    assign rd_addr  = instruction[11:7];
    assign funct3   = instruction[14:12];
    assign rs1_addr = instruction[19:15];
    assign rs2_addr = instruction[24:20];
    assign funct7   = instruction[31:25];

    `include "alu_ops.svh"

    always_comb begin
        // Default control signals
        alu_op    = ALU_ADD;
        use_imm   = 1'b0;
        reg_write = 1'b0;
        valid     = 1'b0;
        mem_read  = 1'b0;
        mem_write = 1'b0;
        case (opcode)
            7'b0110011: begin
                // Decode R-type instructions.
                case (funct3)
                    3'b000: begin
                        if (funct7 == 7'b0000000) begin
                            alu_op = ALU_ADD;
                            reg_write = 1'b1;
                            valid = 1'b1;
                        end
                        else if (funct7 == 7'b0100000) begin
                            alu_op = ALU_SUB;
                            reg_write = 1'b1;
                            valid = 1'b1;
                        end
                    end

                    3'b001: begin
                        if (funct7 == 7'b0000000) begin
                            alu_op = ALU_SLL;
                            reg_write = 1'b1;
                            valid = 1'b1;
                        end
                    end

                    3'b010: begin
                        if (funct7 == 7'b0000000) begin
                            alu_op = ALU_SLT;
                            reg_write = 1'b1;
                            valid = 1'b1;
                        end
                    end

                    3'b011: begin
                        if (funct7 == 7'b0000000) begin
                            alu_op = ALU_SLTU;
                            reg_write = 1'b1;
                            valid = 1'b1;
                        end
                    end

                    3'b100: begin
                        if (funct7 == 7'b0000000) begin
                            alu_op = ALU_XOR;
                            reg_write = 1'b1;
                            valid = 1'b1;
                        end
                    end

                    3'b101: begin
                        if (funct7 == 7'b0000000) begin
                            alu_op = ALU_SRL;
                            reg_write = 1'b1;
                            valid = 1'b1;
                        end
                        else if (funct7 == 7'b0100000) begin
                            alu_op = ALU_SRA;
                            reg_write = 1'b1;
                            valid = 1'b1;
                        end
                    end

                    3'b110: begin
                        if (funct7 == 7'b0000000) begin
                            alu_op = ALU_OR;
                            reg_write = 1'b1;
                            valid = 1'b1;
                        end
                    end
                    
                    3'b111: begin
                        if (funct7 == 7'b0000000) begin
                            alu_op = ALU_AND;
                            reg_write = 1'b1;
                            valid = 1'b1;
                        end
                    end

                    default: begin
                        // Unsupported funct3 for R-type.
                    end
                endcase
            end

            7'b0010011: begin
                // Decode I-type arithmetic instructions.
                case (funct3)
                    3'b000: begin
                        alu_op = ALU_ADD;
                        use_imm = 1'b1;
                        reg_write = 1'b1;
                        valid = 1'b1;
                    end

                    3'b001: begin
                        if (funct7 == 7'b0000000) begin
                            alu_op = ALU_SLL;
                            use_imm = 1'b1;
                            reg_write = 1'b1;
                            valid = 1'b1;
                        end
                    end

                    3'b010: begin
                        alu_op = ALU_SLT;
                        use_imm = 1'b1;
                        reg_write = 1'b1;
                        valid = 1'b1;
                    end

                    3'b011: begin
                        alu_op = ALU_SLTU;
                        use_imm = 1'b1;
                        reg_write = 1'b1;
                        valid = 1'b1;
                    end

                    3'b100: begin
                        alu_op = ALU_XOR;
                        use_imm = 1'b1;
                        reg_write = 1'b1;
                        valid = 1'b1;
                    end

                    3'b101: begin
                        if (funct7 == 7'b0000000) begin
                            alu_op = ALU_SRL;
                            use_imm = 1'b1;
                            reg_write = 1'b1;
                            valid = 1'b1;
                        end
                        else if (funct7 == 7'b0100000) begin
                            alu_op = ALU_SRA;
                            use_imm = 1'b1;
                            reg_write = 1'b1;
                            valid = 1'b1;
                        end
                    end

                    3'b110: begin
                        alu_op = ALU_OR;
                        use_imm = 1'b1;
                        reg_write = 1'b1;
                        valid = 1'b1;
                    end

                    3'b111: begin
                        alu_op = ALU_AND;
                        use_imm = 1'b1;
                        reg_write = 1'b1;
                        valid = 1'b1;
                    end

                    default: begin
                        // Unsupported funct3 for I-type arithmetic.
                    end
                endcase
            end

            7'b0000011: begin
                case (funct3)
                    3'b010: begin
                        // Decode I-type load instructions (e.g., LW).
                        alu_op = ALU_ADD; // For address calculation
                        use_imm = 1'b1;
                        reg_write = 1'b1;
                        valid = 1'b1;
                        mem_read = 1'b1;
                    end
                    
                    default: begin
                        // Unsupported funct3 for I-type load.
                    end
                endcase
            end

            7'b0100011: begin
                case (funct3)
                    3'b010: begin
                        // Decode S-type store instructions (e.g., SW).
                        alu_op = ALU_ADD; // For address calculation
                        use_imm = 1'b1;
                        valid = 1'b1;
                        mem_write = 1'b1;
                    end

                    default: begin
                        // Unsupported funct3 for S-type store.
                    end
                endcase
            end

            default: begin
                // Unsupported instruction.
            end
        endcase
    end

endmodule
