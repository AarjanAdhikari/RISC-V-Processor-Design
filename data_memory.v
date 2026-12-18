
module data_memory (
    input  wire        clk,
    input  wire        MemRead,
    input  wire        MemWrite,
    input  wire [31:0] address,
    input  wire [31:0] WriteData,
    output wire [31:0] ReadData
);

    reg [31:0] mem [0:255];

    integer i;

    initial begin
        for (i = 0; i < 256; i = i + 1)
            mem[i] = 32'b0;
    end

    // Asynchronous read
    assign ReadData = MemRead ? mem[address[9:2]] : 32'b0;

    // Synchronous write
    always @(posedge clk) begin
        if (MemWrite)
            mem[address[9:2]] <= WriteData;
    end

endmodule
