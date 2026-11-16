
module nova8_cpu_stepper #(
    parameter PROGRAM_FILE = "",
    parameter DEBOUNCE_CYCLES = 100000
) (
    input wire clk,
    input wire reset,
    input wire manual_mode,
    input wire step_button,
    output wire [7:0] pc,
    output wire halted
);

    reg [1:0] button_sync;
    reg debounced_button;
    reg [31:0] debounce_count;
    reg step_pulse;

    wire clock_enable;

    assign clock_enable = !manual_mode || step_pulse;

    always @(posedge clk) begin
        if (reset) begin
            button_sync <= 2'b00;
            debounced_button <= 1'b0;
            debounce_count <= 0;
            step_pulse <= 1'b0;
        end else begin
            button_sync <= {button_sync[0], step_button};
            step_pulse <= 1'b0;

            if (button_sync[1] == debounced_button) begin
                debounce_count <= 0;
            end else if (debounce_count >= DEBOUNCE_CYCLES - 1) begin
                debounced_button <= button_sync[1];
                debounce_count <= 0;

                if (button_sync[1])
                    step_pulse <= 1'b1;
            end else begin
                debounce_count <= debounce_count + 1'b1;
            end
        end
    end

    nova8_cpu_core #(
        .PROGRAM_FILE(PROGRAM_FILE)
    ) processor (
        .clk(clk),
        .reset(reset),
        .clock_enable(clock_enable),
        .pc(pc),
        .halted(halted)
    );

endmodule
