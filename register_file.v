
module register_file (
    input wire clk,
    input wire RegWrite,

    input wire [4:0] ReadReg1,
    input wire [4:0] ReadReg2,
    input wire [4:0] WriteReg,

    input wire [31:0] WriteData,

    output wire [31:0] ReadData1,
    output wire [31:0] ReadData2
);

    reg [31:0] registers [0:31];

    // Two asynchronous read ports
    assign ReadData1 = (ReadReg1 == 0) ? 32'b0 : registers[ReadReg1];
    assign ReadData2 = (ReadReg2 == 0) ? 32'b0 : registers[ReadReg2];

    // One synchronous write port
    always @(posedge clk) begin
        if (RegWrite && (WriteReg != 0))
            registers[WriteReg] <= WriteData;
    end

endmodule
