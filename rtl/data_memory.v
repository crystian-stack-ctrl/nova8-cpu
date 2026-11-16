
module nova8_data_memory (
    input wire clk,
    input wire write_enable,
    input wire [7:0] address,
    input wire [7:0] write_data,

    output wire [7:0] read_data
);

    // 256 locations, each storing 8 bits
    reg [7:0] memory [0:255];

    integer i;

    // Initialize memory to zero
    initial begin
        for (i = 0; i < 256; i = i + 1) begin
            memory[i] = 8'b0;
        end
    end

    // Write data on the rising clock edge
    always @(posedge clk) begin
        if (write_enable) begin
            memory[address] <= write_data;
        end
    end

    // Asynchronous memory read
    assign read_data = memory[address];

endmodule
