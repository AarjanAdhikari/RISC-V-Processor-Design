
module instruction_memory (
    input  wire [31:0] address,
    output wire [31:0] instruction
);

    reg [31:0] mem [0:255];

    // Initialize unused instruction slots to zero
    integer i;

    initial begin
        for (i = 0; i < 256; i = i + 1)
            mem[i] = 32'b0;
    end

    // Asynchronous instruction read
    assign instruction = mem[address[9:2]];

endmodule
