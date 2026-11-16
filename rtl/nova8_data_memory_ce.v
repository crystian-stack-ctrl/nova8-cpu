module nova8_data_memory_ce (
    input wire clk,
    input wire reset,
    input wire clock_enable,
    input wire write_enable,
    input wire [7:0] address,
    input wire [7:0] write_data,
    output wire [7:0] read_data
);

    reg [7:0] memory [0:255];
    integer i;

    always @(posedge clk) begin
        if (reset) begin
            for (i = 0; i < 256; i = i + 1)
                memory[i] <= 8'b0;
        end
        else if (clock_enable && write_enable) begin
            memory[address] <= write_data;
        end
    end

    assign read_data = memory[address];

endmodule