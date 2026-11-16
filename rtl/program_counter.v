
module nova8_program_counter (
    input wire clk,
    input wire reset,
    input wire enable,
    input wire jump,
    input wire [7:0] jump_address,

    output reg [7:0] pc
);

    always @(posedge clk) begin
        if (reset) begin
            pc <= 8'b0;
        end
        else if (jump) begin
            pc <= jump_address;
        end
        else if (enable) begin
            pc <= pc + 1'b1;
        end
    end

endmodule
