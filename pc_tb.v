
`timescale 1ns/1ps

module pc_tb;

    reg clk;
    reg reset;
    reg [31:0] next_pc;

    wire [31:0] current_pc;

    integer errors = 0;

    pc uut (
        .clk(clk),
        .reset(reset),
        .next_pc(next_pc),
        .current_pc(current_pc)
    );

    always #5 clk = ~clk;

    task check;
        input [31:0] expected;
        input [8*30:1] test_name;

        begin
            #1;
            if (current_pc !== expected) begin
                $display("FAIL: %0s Expected=%h Actual=%h",
                         test_name, expected, current_pc);
                errors = errors + 1;
            end
            else begin
                $display("PASS: %0s", test_name);
            end
        end
    endtask

    initial begin

        clk = 0;
        reset = 1;
        next_pc = 0;

        $dumpfile("pc_wave.vcd");
        $dumpvars(0, pc_tb);

        $display("===== PROGRAM COUNTER TESTS =====");

        // Reset PC
        @(posedge clk);
        #1;
        check(32'h00000000, "Reset PC");

        // First instruction
        @(negedge clk);
        reset = 0;
        next_pc = 32'h00000004;

        @(posedge clk);
        #1;
        check(32'h00000004, "PC advances to 4");

        // Second instruction
        @(negedge clk);
        next_pc = 32'h00000008;

        @(posedge clk);
        #1;
        check(32'h00000008, "PC advances to 8");

        // Third instruction
        @(negedge clk);
        next_pc = 32'h0000000C;

        @(posedge clk);
        #1;
        check(32'h0000000C, "PC advances to 12");

        // Simulate a branch or jump
        @(negedge clk);
        next_pc = 32'h00000040;

        @(posedge clk);
        #1;
        check(32'h00000040, "Branch or jump target");

        // Reset again
        @(negedge clk);
        reset = 1;

        @(posedge clk);
        #1;
        check(32'h00000000, "Reset again");

        $display("=================================");

        if (errors == 0)
            $display("ALL PC TESTS PASSED!");
        else
            $display("TOTAL FAILURES: %0d", errors);

        $finish;
    end

endmodule
