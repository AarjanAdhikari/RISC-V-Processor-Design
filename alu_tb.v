
`timescale 1ns/1ps

module alu_tb;

    reg [31:0] A, B;
    reg [3:0] ALU_Sel;

    wire [31:0] ALU_Out;
    wire Zero;

    integer errors = 0;

    alu uut (
        .A(A),
        .B(B),
        .ALU_Sel(ALU_Sel),
        .ALU_Out(ALU_Out),
        .Zero(Zero)
    );

    task check_result;
        input [31:0] expected;
        input [8*30:1] test_name;
        begin
            #10;
            if (ALU_Out !== expected) begin
                $display("FAIL: %0s | Expected=%h Actual=%h",
                         test_name, expected, ALU_Out);
                errors = errors + 1;
            end
            else begin
                $display("PASS: %0s | Result=%h",
                         test_name, ALU_Out);
            end

            if (Zero !== (expected == 32'b0)) begin
                $display("FAIL: Zero flag incorrect!");
                errors = errors + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("alu_wave.vcd");
        $dumpvars(0, alu_tb);

        $display("===== RV32I ALU TESTS =====");

        A = 32'd10; B = 32'd5;
        ALU_Sel = 4'b0000;
        check_result(32'd15, "ADD");

        A = 32'hFFFFFFFF; B = 32'd1;
        ALU_Sel = 4'b0000;
        check_result(32'd0, "ADD wraparound");

        A = 32'd10; B = 32'd5;
        ALU_Sel = 4'b0001;
        check_result(32'd5, "SUB");

        A = 32'hF0F0F0F0; B = 32'h0F0F0F0F;
        ALU_Sel = 4'b0010;
        check_result(32'd0, "AND");

        A = 32'hF0F0F0F0; B = 32'h0F0F0F0F;
        ALU_Sel = 4'b0011;
        check_result(32'hFFFFFFFF, "OR");

        A = 32'hAAAAAAAA; B = 32'hAAAAAAAA;
        ALU_Sel = 4'b0100;
        check_result(32'd0, "XOR");

        A = 32'd0; B = 32'd0;
        ALU_Sel = 4'b0101;
        check_result(32'hFFFFFFFF, "NOT");

        A = 32'd1; B = 32'd4;
        ALU_Sel = 4'b0110;
        check_result(32'd16, "SLL");

        A = 32'd16; B = 32'd2;
        ALU_Sel = 4'b0111;
        check_result(32'd4, "SRL");

        A = 32'h80000000; B = 32'd1;
        ALU_Sel = 4'b1000;
        check_result(32'hC0000000, "SRA");

        A = 32'hFFFFFFFF; B = 32'd1;
        ALU_Sel = 4'b1001;
        check_result(32'd1, "SLT signed");

        A = 32'hFFFFFFFF; B = 32'd1;
        ALU_Sel = 4'b1010;
        check_result(32'd0, "SLTU unsigned");

        $display("==========================");

        if (errors == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("TOTAL FAILURES: %0d", errors);

        $finish;

    end

endmodule
