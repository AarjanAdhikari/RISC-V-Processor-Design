
`timescale 1ns/1ps

module register_file_tb;

    reg clk;
    reg RegWrite;

    reg [4:0] ReadReg1;
    reg [4:0] ReadReg2;
    reg [4:0] WriteReg;

    reg [31:0] WriteData;

    wire [31:0] ReadData1;
    wire [31:0] ReadData2;

    integer errors = 0;

    register_file uut (
        .clk(clk),
        .RegWrite(RegWrite),
        .ReadReg1(ReadReg1),
        .ReadReg2(ReadReg2),
        .WriteReg(WriteReg),
        .WriteData(WriteData),
        .ReadData1(ReadData1),
        .ReadData2(ReadData2)
    );

    always #5 clk = ~clk;

    task check;
        input [31:0] expected;
        input [31:0] actual;
        input [8*30:1] test_name;
        begin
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

        clk = 0;
        RegWrite = 0;
        ReadReg1 = 0;
        ReadReg2 = 0;
        WriteReg = 0;
        WriteData = 0;

        $dumpfile("register_file_wave.vcd");
        $dumpvars(0, register_file_tb);

        $display("===== REGISTER FILE TESTS =====");

        // Write 42 into x5
        @(negedge clk);
        RegWrite = 1;
        WriteReg = 5;
        WriteData = 42;

        @(posedge clk);
        #1;
        RegWrite = 0;

        ReadReg1 = 5;
        #1;
        check(32'd42, ReadData1, "Read x5");

        // Write 99 into x6
        @(negedge clk);
        RegWrite = 1;
        WriteReg = 6;
        WriteData = 99;

        @(posedge clk);
        #1;
        RegWrite = 0;

        ReadReg2 = 6;
        #1;
        check(32'd99, ReadData2, "Read x6");

        // Read both ports simultaneously
        ReadReg1 = 5;
        ReadReg2 = 6;
        #1;
        check(32'd42, ReadData1, "Read port 1");
        check(32'd99, ReadData2, "Read port 2");

        // Check x0 always returns zero
        ReadReg1 = 0;
        #1;
        check(32'd0, ReadData1, "x0 always zero");

        // Attempt to write to x0
        @(negedge clk);
        RegWrite = 1;
        WriteReg = 0;
        WriteData = 12345;

        @(posedge clk);
        #1;
        RegWrite = 0;

        ReadReg1 = 0;
        #1;
        check(32'd0, ReadData1, "Cannot overwrite x0");

        $display("==============================");

        if (errors == 0)
            $display("ALL REGISTER FILE TESTS PASSED!");
        else
            $display("TOTAL FAILURES: %0d", errors);

        $finish;

    end

endmodule
         