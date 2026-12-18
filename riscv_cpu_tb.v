
module riscv_cpu_tb;

    reg clk;
    reg reset;
    wire [31:0] current_pc;

    riscv_cpu uut (
        .clk(clk),
        .reset(reset),
        .current_pc(current_pc)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        // Load test program
        uut.imem.mem[0] = 32'h00500093; // ADDI x1, x0, 5
        uut.imem.mem[1] = 32'h00A00113; // ADDI x2, x0, 10
        uut.imem.mem[2] = 32'h002081B3; // ADD x3, x1, x2
        uut.imem.mem[3] = 32'h00302023; // SW x3, 0(x0)
        uut.imem.mem[4] = 32'h00002203; // LW x4, 0(x0)
        uut.imem.mem[5] = 32'h00418463; // BEQ x3, x4, +8
        uut.imem.mem[6] = 32'h06300293; // ADDI x5, x0, 99 (skip)
        uut.imem.mem[7] = 32'h00700293; // ADDI x5, x0, 7

        // Reset CPU
        reset = 1;
        repeat (2) @(posedge clk);

        @(negedge clk);
        reset = 0;

        // Allow program to execute
        repeat (10) @(posedge clk);
        #1;

        // Check results
        $display("--------------------------------");
        $display("      RISC-V CPU TEST RESULTS");
        $display("--------------------------------");

        if (uut.rf.registers[1] === 32'd5)
            $display("PASS: x1 = 5");
        else
            $display("FAIL: x1 = %d", uut.rf.registers[1]);

        if (uut.rf.registers[2] === 32'd10)
            $display("PASS: x2 = 10");
        else
            $display("FAIL: x2 = %d", uut.rf.registers[2]);

        if (uut.rf.registers[3] === 32'd15)
            $display("PASS: x3 = 15");
        else
            $display("FAIL: x3 = %d", uut.rf.registers[3]);

        if (uut.rf.registers[4] === 32'd15)
            $display("PASS: x4 = 15");
        else
            $display("FAIL: x4 = %d", uut.rf.registers[4]);

        if (uut.dmem.mem[0] === 32'd15)
            $display("PASS: Memory[0] = 15");
        else
            $display("FAIL: Memory[0] = %d", uut.dmem.mem[0]);

        if (uut.rf.registers[5] === 32'd7)
            $display("PASS: Branch worked; x5 = 7");
        else
            $display("FAIL: Branch result; x5 = %d", uut.rf.registers[5]);

        if (uut.rf.registers[5] !== 32'd99)
            $display("PASS: Instruction after branch was skipped");
        else
            $display("FAIL: Branch did not skip instruction");

        $display("--------------------------------");

        $finish;
    end

endmodule
