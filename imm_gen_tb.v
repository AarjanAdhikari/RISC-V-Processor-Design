
`timescale 1ns/1ps

module imm_gen_tb;

    reg [31:0] instr;
    wire [31:0] imm;

    integer errors = 0;

    imm_gen uut (
        .instr(instr),
        .imm(imm)
    );

    task check;
        input [31:0] expected;
        input [8*30:1] test_name;
        begin
            #1;
            if (imm !== expected) begin
                $display("FAIL: %0s Expected=%h Actual=%h",
                         test_name, expected, imm);
                errors = errors + 1;
            end
            else begin
                $display("PASS: %0s", test_name);
            end
        end
    endtask

    initial begin

        $dumpfile("imm_gen_wave.vcd");
        $dumpvars(0, imm_gen_tb);

        $display("===== IMMEDIATE GENERATOR TESTS =====");

        // I-type: +291
        instr = {12'h123, 5'd2, 3'b000, 5'd1, 7'b0010011};
        check(32'h00000123, "I-type positive");

        // I-type: -3
        instr = {12'hFFD, 5'd2, 3'b000, 5'd1, 7'b0010011};
        check(32'hFFFFFFFD, "I-type negative");

        // S-type: +100
        instr = {7'b0000011, 5'd2, 5'd1, 3'b010,
                 5'b00100, 7'b0100011};
        check(32'h00000064, "S-type positive");

        // B-type: +16
        instr = {1'b0, 6'b000000, 5'd2, 5'd1,
                 3'b000, 4'b1000, 1'b0, 7'b1100011};
        check(32'h00000010, "B-type positive");

        // U-type: 0xABCDE000
        instr = {20'hABCDE, 5'd1, 7'b0110111};
        check(32'hABCDE000, "U-type");

        // J-type: +32
        instr = {1'b0, 10'b0000010000, 1'b0,
                 8'b00000000, 5'd1, 7'b1101111};
        check(32'h00000020, "J-type positive");

        $display("======================================");

        if (errors == 0)
            $display("ALL IMMEDIATE GENERATOR TESTS PASSED!");
        else
            $display("TOTAL FAILURES: %0d", errors);

        $finish;
    end

endmodule
