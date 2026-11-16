module nova8_program_counter_ce (
    input wire clk,
    input wire reset,
    input wire clock_enable,
    input wire enable,
    input wire jump,
    input wire [7:0] jump_address,
    output reg [7:0] pc
);

    always @(posedge clk) begin
        if (reset)
            pc <= 8'b0;
        else if (clock_enable) begin
            if (jump)
                pc <= jump_address;
            else if (enable)
                pc <= pc + 1'b1;
        end
    end

endmodule