
`timescale 1ns/1ps

module instruction_memory_tb;

    reg [31:0] address;
    wire [31:0] instruction;

    integer errors = 0;

    instruction_memory uut (
        .address(address),
        .instruction(instruction)
    );

    task check;
        input [31:0] expected;
        input [8*30:1] test_name;
        begin
            #1;
            if (instruction !== expected) begin
                $display("FAIL: %0s Expected=%h Actual=%h",
                         test_name, expected, instruction);
                errors = errors + 1;
            end
            else begin
                $display("PASS: %0s", test_name);
            end
        end
    endtask

    initial begin

        $dumpfile("instruction_memory_wave.vcd");
        $dumpvars(0, instruction_memory_tb);

        $display("===== INSTRUCTION MEMORY TESTS =====");

        // Load sample instructions into memory
        uut.mem[0] = 32'h00500093;
        uut.mem[1] = 32'h00308133;
        uut.mem[2] = 32'h00202023;

        // Read first instruction
        address = 32'h00000000;
        check(32'h00500093, "Instruction at address 0");

        // Read second instruction
        address = 32'h00000004;
        check(32'h00308133, "Instruction at address 4");

        // Read third instruction
        address = 32'h00000008;
        check(32'h00202023, "Instruction at address 8");

        // Read unused location
        address = 32'h0000000C;
        check(32'h00000000, "Empty instruction slot");

        $display("====================================");

        if (errors == 0)
            $display("ALL INSTRUCTION MEMORY TESTS PASSED!");
        else
            $display("TOTAL FAILURES: %0d", errors);

        $finish;

    end

endmodule
