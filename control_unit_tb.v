
`timescale 1ns/1ps

module control_unit_tb;

    reg [6:0] opcode;
    reg [2:0] funct3;
    reg [6:0] funct7;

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

    integer errors = 0;

    wire [19:0] actual = {
        Valid, RegWrite, ALUSrc, MemRead, MemWrite,
        MemToReg, Branch, Jump, Link, PCToALU,
        ALUControl, ImmType, BranchType
    };

    control_unit uut (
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

    task check;
        input [19:0] expected;
        input [8*30:1] test_name;

        begin
            #1;

            if (actual !== expected) begin
                $display("FAIL: %0s Expected=%h Actual=%h",
                         test_name, expected, actual);
                errors = errors + 1;
            end
            else begin
                $display("PASS: %0s", test_name);
            end
        end
    endtask

    initial begin

        $dumpfile("control_unit_wave.vcd");
        $dumpvars(0, control_unit_tb);

        $display("===== CONTROL UNIT TESTS =====");

        // ADD
        opcode = 7'b0110011;
        funct3 = 3'b000;
        funct7 = 7'b0000000;
        check(20'hC0000, "ADD");

        // SUB
        funct7 = 7'b0100000;
        check(20'hC0040, "SUB");

        // ADDI
        opcode = 7'b0010011;
        funct3 = 3'b000;
        funct7 = 7'b0000000;
        check(20'hE0000, "ADDI");

        // LW
        opcode = 7'b0000011;
        funct3 = 3'b010;
        check(20'hF4000, "LW");

        // SW
        opcode = 7'b0100011;
        check(20'hA8008, "SW");

        // BEQ
        opcode = 7'b1100011;
        funct3 = 3'b000;
        check(20'h82050, "BEQ");

        // LUI
        opcode = 7'b0110111;
        funct3 = 3'b000;
        check(20'hE0018, "LUI");

        // AUIPC
        opcode = 7'b0010111;
        check(20'hE0418, "AUIPC");

        // JAL
        opcode = 7'b1101111;
        check(20'hC1820, "JAL");

        // JALR
        opcode = 7'b1100111;
        funct3 = 3'b000;
        check(20'hE1800, "JALR");

        // Invalid opcode
        opcode = 7'b1111111;
        check(20'h00000, "Invalid opcode");

        $display("==============================");

        if (errors == 0)
            $display("ALL CONTROL UNIT TESTS PASSED!");
        else
            $display("TOTAL FAILURES: %0d", errors);

        $finish;
    end

endmodule
