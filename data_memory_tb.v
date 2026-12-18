
`timescale 1ns/1ps

module data_memory_tb;

    reg clk;
    reg MemRead;
    reg MemWrite;

    reg [31:0] address;
    reg [31:0] WriteData;

    wire [31:0] ReadData;

    integer errors = 0;

    data_memory uut (
        .clk(clk),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .address(address),
        .WriteData(WriteData),
        .ReadData(ReadData)
    );

    always #5 clk = ~clk;

    task check;
        input [31:0] expected;
        input [8*30:1] test_name;
        begin
            #1;
            if (ReadData !== expected) begin
                $display("FAIL: %0s Expected=%h Actual=%h",
                         test_name, expected, ReadData);
                errors = errors + 1;
            end
            else begin
                $display("PASS: %0s", test_name);
            end
        end
    endtask

    initial begin

        clk = 0;
        MemRead = 0;
        MemWrite = 0;
        address = 0;
        WriteData = 0;

        $dumpfile("data_memory_wave.vcd");
        $dumpvars(0, data_memory_tb);

        $display("===== DATA MEMORY TESTS =====");

        // Write 42 to address 0
        @(negedge clk);
        address = 32'h00000000;
        WriteData = 32'd42;
        MemWrite = 1;

        @(posedge clk);
        #1;
        MemWrite = 0;

        // Read address 0
        MemRead = 1;
        #1;
        check(32'd42, "Read address 0");

        // Write 99 to address 4
        @(negedge clk);
        address = 32'h00000004;
        WriteData = 32'd99;
        MemWrite = 1;

        @(posedge clk);
        #1;
        MemWrite = 0;

        // Read address 4
        MemRead = 1;
        #1;
        check(32'd99, "Read address 4");

        // Confirm first location is unchanged
        address = 32'h00000000;
        #1;
        check(32'd42, "First location unchanged");

        // Disable reading
        MemRead = 0;
        #1;
        check(32'd0, "Read disabled");

        $display("==============================");

        if (errors == 0)
            $display("ALL DATA MEMORY TESTS PASSED!");
        else
            $display("TOTAL FAILURES: %0d", errors);

        $finish;

    end

endmodule
