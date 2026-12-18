
module control_unit (
    input wire [6:0] opcode,
    input wire [2:0] funct3,
    input wire [6:0] funct7,

    output reg Valid,
    output reg RegWrite,
    output reg ALUSrc,
    output reg MemRead,
    output reg MemWrite,
    output reg MemToReg,
    output reg Branch,
    output reg Jump,
    output reg Link,
    output reg PCToALU,

    output reg [3:0] ALUControl,
    output reg [2:0] ImmType,
    output reg [2:0] BranchType
);

    // ALU control codes
    localparam ADD  = 4'b0000;
    localparam SUB  = 4'b0001;
    localparam AND_ = 4'b0010;
    localparam OR_  = 4'b0011;
    localparam XOR_ = 4'b0100;
    localparam SLL  = 4'b0110;
    localparam SRL  = 4'b0111;
    localparam SRA  = 4'b1000;
    localparam SLT  = 4'b1001;
    localparam SLTU = 4'b1010;

    // Immediate type codes
    localparam I_TYPE = 3'b000;
    localparam S_TYPE = 3'b001;
    localparam B_TYPE = 3'b010;
    localparam U_TYPE = 3'b011;
    localparam J_TYPE = 3'b100;

    always @(*) begin

        // Safe default values
        Valid       = 0;
        RegWrite    = 0;
        ALUSrc      = 0;
        MemRead     = 0;
        MemWrite    = 0;
        MemToReg    = 0;
        Branch      = 0;
        Jump        = 0;
        Link        = 0;
        PCToALU     = 0;

        ALUControl  = ADD;
        ImmType     = I_TYPE;
        BranchType  = 3'b000;

        case (opcode)

            // R-type instructions
            7'b0110011: begin
                case (funct3)

                    3'b000: begin
                        if (funct7 == 7'b0000000) begin
                            Valid = 1;
                            RegWrite = 1;
                            ALUControl = ADD;
                        end
                        else if (funct7 == 7'b0100000) begin
                            Valid = 1;
                            RegWrite = 1;
                            ALUControl = SUB;
                        end
                    end

                    3'b001: begin
                        if (funct7 == 7'b0000000) begin
                            Valid = 1;
                            RegWrite = 1;
                            ALUControl = SLL;
                        end
                    end

                    3'b010: begin
                        if (funct7 == 7'b0000000) begin
                            Valid = 1;
                            RegWrite = 1;
                            ALUControl = SLT;
                        end
                    end

                    3'b011: begin
                        if (funct7 == 7'b0000000) begin
                            Valid = 1;
                            RegWrite = 1;
                            ALUControl = SLTU;
                        end
                    end

                    3'b100: begin
                        if (funct7 == 7'b0000000) begin
                            Valid = 1;
                            RegWrite = 1;
                            ALUControl = XOR_;
                        end
                    end

                    3'b101: begin
                        if (funct7 == 7'b0000000) begin
                            Valid = 1;
                            RegWrite = 1;
                            ALUControl = SRL;
                        end
                        else if (funct7 == 7'b0100000) begin
                            Valid = 1;
                            RegWrite = 1;
                            ALUControl = SRA;
                        end
                    end

                    3'b110: begin
                        if (funct7 == 7'b0000000) begin
                            Valid = 1;
                            RegWrite = 1;
                            ALUControl = OR_;
                        end
                    end

                    3'b111: begin
                        if (funct7 == 7'b0000000) begin
                            Valid = 1;
                            RegWrite = 1;
                            ALUControl = AND_;
                        end
                    end

                endcase
            end

            // I-type arithmetic instructions
            7'b0010011: begin
                ImmType = I_TYPE;

                case (funct3)

                    3'b000: begin
                        Valid = 1;
                        RegWrite = 1;
                        ALUSrc = 1;
                        ALUControl = ADD;
                    end

                    3'b010: begin
                        Valid = 1;
                        RegWrite = 1;
                        ALUSrc = 1;
                        ALUControl = SLT;
                    end

                    3'b011: begin
                        Valid = 1;
                        RegWrite = 1;
                        ALUSrc = 1;
                        ALUControl = SLTU;
                    end

                    3'b100: begin
                        Valid = 1;
                        RegWrite = 1;
                        ALUSrc = 1;
                        ALUControl = XOR_;
                    end

                    3'b110: begin
                        Valid = 1;
                        RegWrite = 1;
                        ALUSrc = 1;
                        ALUControl = OR_;
                    end

                    3'b111: begin
                        Valid = 1;
                        RegWrite = 1;
                        ALUSrc = 1;
                        ALUControl = AND_;
                    end

                    3'b001: begin
                        if (funct7 == 7'b0000000) begin
                            Valid = 1;
                            RegWrite = 1;
                            ALUSrc = 1;
                            ALUControl = SLL;
                        end
                    end

                    3'b101: begin
                        if (funct7 == 7'b0000000) begin
                            Valid = 1;
                            RegWrite = 1;
                            ALUSrc = 1;
                            ALUControl = SRL;
                        end
                        else if (funct7 == 7'b0100000) begin
                            Valid = 1;
                            RegWrite = 1;
                            ALUSrc = 1;
                            ALUControl = SRA;
                        end
                    end

                endcase
            end

            // LW
            7'b0000011: begin
                if (funct3 == 3'b010) begin
                    Valid = 1;
                    RegWrite = 1;
                    ALUSrc = 1;
                    MemRead = 1;
                    MemToReg = 1;
                    ALUControl = ADD;
                    ImmType = I_TYPE;
                end
            end

            // SW
            7'b0100011: begin
                if (funct3 == 3'b010) begin
                    Valid = 1;
                    ALUSrc = 1;
                    MemWrite = 1;
                    ALUControl = ADD;
                    ImmType = S_TYPE;
                end
            end

            // Branch instructions
            7'b1100011: begin
                case (funct3)

                    3'b000,
                    3'b001: begin
                        Valid = 1;
                        Branch = 1;
                        ALUControl = SUB;
                    end

                    3'b100,
                    3'b101: begin
                        Valid = 1;
                        Branch = 1;
                        ALUControl = SLT;
                    end

                    3'b110,
                    3'b111: begin
                        Valid = 1;
                        Branch = 1;
                        ALUControl = SLTU;
                    end

                endcase

                BranchType = funct3;
                ImmType = B_TYPE;
            end

            // LUI
            7'b0110111: begin
                Valid = 1;
                RegWrite = 1;
                ALUSrc = 1;
                ALUControl = ADD;
                ImmType = U_TYPE;
            end

            // AUIPC
            7'b0010111: begin
                Valid = 1;
                RegWrite = 1;
                ALUSrc = 1;
                PCToALU = 1;
                ALUControl = ADD;
                ImmType = U_TYPE;
            end

            // JAL
            7'b1101111: begin
                Valid = 1;
                RegWrite = 1;
                Jump = 1;
                Link = 1;
                ImmType = J_TYPE;
            end

            // JALR
            7'b1100111: begin
                if (funct3 == 3'b000) begin
                    Valid = 1;
                    RegWrite = 1;
                    ALUSrc = 1;
                    Jump = 1;
                    Link = 1;
                    ALUControl = ADD;
                    ImmType = I_TYPE;
                end
            end

        endcase
    end

endmodule
