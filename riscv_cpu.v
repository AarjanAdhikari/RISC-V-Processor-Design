
module riscv_cpu (
    input wire clk,
    input wire reset,
    output wire [31:0] current_pc
);

    // Program counter
    wire [31:0] next_pc;
    wire [31:0] pc_plus4;

    assign pc_plus4 = current_pc + 32'd4;

    pc program_counter (
        .clk(clk),
        .reset(reset),
        .next_pc(next_pc),
        .current_pc(current_pc)
    );

    // Instruction memory
    wire [31:0] instruction;

    instruction_memory imem (
        .address(current_pc),
        .instruction(instruction)
    );

    // Instruction fields
    wire [6:0] opcode = instruction[6:0];
    wire [4:0] rd = instruction[11:7];
    wire [2:0] funct3 = instruction[14:12];
    wire [4:0] rs1 = instruction[19:15];
    wire [4:0] rs2 = instruction[24:20];
    wire [6:0] funct7 = instruction[31:25];

    // Control unit
    wire Valid;
    wire RegWrite;
    wire ALUSrc;
    wire MemRead;
    wire MemWrite;
    wire MemToReg;
    wire Branch;
    wire Jump;
    wire Link;
    wire PCToALU;

    wire [3:0] ALUControl;
    wire [2:0] ImmType;
    wire [2:0] BranchType;

    control_unit control (
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),
        .Valid(Valid),
        .RegWrite(RegWrite),
        .ALUSrc(ALUSrc),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .MemToReg(MemToReg),
        .Branch(Branch),
        .Jump(Jump),
        .Link(Link),
        .PCToALU(PCToALU),
        .ALUControl(ALUControl),
        .ImmType(ImmType),
        .BranchType(BranchType)
    );

    // Register file
    wire [31:0] read_data1;
    wire [31:0] read_data2;
    wire [31:0] write_back_data;

    register_file rf (
        .clk(clk),
        .RegWrite(RegWrite && Valid),
        .ReadReg1(rs1),
        .ReadReg2(rs2),
        .WriteReg(rd),
        .WriteData(write_back_data),
        .ReadData1(read_data1),
        .ReadData2(read_data2)
    );

    // Immediate generator
    wire [31:0] immediate;

    imm_gen immediate_generator (
        .instr(instruction),
        .imm(immediate)
    );

    // ALU input selection
    reg [31:0] alu_input_a;
    reg [31:0] alu_input_b;

    always @(*) begin
        // AUIPC and JAL use the current PC.
        if (PCToALU || opcode == 7'b1101111)
            alu_input_a = current_pc;
        // LUI adds its immediate to zero.
        else if (opcode == 7'b0110111)
            alu_input_a = 32'b0;
        else
            alu_input_a = read_data1;

        // JAL and JALR always use their immediate.
        if (ALUSrc || opcode == 7'b1101111 ||
            opcode == 7'b1100111)
            alu_input_b = immediate;
        else
            alu_input_b = read_data2;
    end

    // ALU
    wire [31:0] alu_result;
    wire alu_zero;

    alu arithmetic_logic_unit (
        .A(alu_input_a),
        .B(alu_input_b),
        .ALU_Sel(ALUControl),
        .ALU_Out(alu_result),
        .Zero(alu_zero)
    );

    // Data memory
    wire [31:0] memory_read_data;

    data_memory dmem (
        .clk(clk),
        .MemRead(MemRead && Valid),
        .MemWrite(MemWrite && Valid),
        .address(alu_result),
        .WriteData(read_data2),
        .ReadData(memory_read_data)
    );

    // Write-back selection
    assign write_back_data =
        Link       ? pc_plus4 :
        MemToReg   ? memory_read_data :
                     alu_result;

    // Branch comparison
    reg branch_condition;

    always @(*) begin
        case (BranchType)
            3'b000: branch_condition = (read_data1 == read_data2); // BEQ
            3'b001: branch_condition = (read_data1 != read_data2); // BNE
            3'b100: branch_condition = ($signed(read_data1) < $signed(read_data2)); // BLT
            3'b101: branch_condition = ($signed(read_data1) >= $signed(read_data2)); // BGE
            3'b110: branch_condition = (read_data1 < read_data2); // BLTU
            3'b111: branch_condition = (read_data1 >= read_data2); // BGEU
            default: branch_condition = 1'b0;
        endcase
    end

    // Next PC selection
    wire [31:0] branch_target;
    wire [31:0] jalr_target;

    assign branch_target = current_pc + immediate;
    assign jalr_target = {alu_result[31:1], 1'b0};

    assign next_pc =
        (Valid && Jump && opcode == 7'b1100111) ? jalr_target :
        (Valid && Jump) ? branch_target :
        (Valid && Branch && branch_condition) ? branch_target :
        pc_plus4;

endmodule
