
module nova8_register_file (
    input wire clk,
    input wire reset,

    input wire write_enable,
    input wire [2:0] write_address,
    input wire [7:0] write_data,

    input wire [2:0] read_address_a,
    input wire [2:0] read_address_b,

    output wire [7:0] read_data_a,
    output wire [7:0] read_data_b
);

    // Eight 8-bit registers
    reg [7:0] registers [0:7];

    integer i;

    // Reset and write operations
    always @(posedge clk) begin
        if (reset) begin
            for (i = 0; i < 8; i = i + 1)
                registers[i] <= 8'b0;
        end
        else if (write_enable) begin
            registers[write_address] <= write_data;
        end
    end

    // Two independent asynchronous read ports
    assign read_data_a = registers[read_address_a];
    assign read_data_b = registers[read_address_b];

endmodule
