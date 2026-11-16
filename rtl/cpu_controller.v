
module nova8_cpu_controller (
    input wire clk,
    input wire reset,
    input wire halt_instruction,
    input wire memory_instruction,
    input wire writeback_instruction,

    output reg instruction_read,
    output reg decode_enable,
    output reg execute_enable,
    output reg memory_enable,
    output reg writeback_enable,
    output reg halted,

    output reg [2:0] state
);

    localparam FETCH     = 3'd0;
    localparam DECODE    = 3'd1;
    localparam EXECUTE   = 3'd2;
    localparam MEMORY    = 3'd3;
    localparam WRITEBACK = 3'd4;
    localparam HALTED    = 3'd5;

    always @(posedge clk) begin
        if (reset)
            state <= FETCH;
        else begin
            case (state)

                FETCH:
                    state <= DECODE;

                DECODE:
                    if (halt_instruction)
                        state <= HALTED;
                    else
                        state <= EXECUTE;

                EXECUTE:
                    if (memory_instruction)
                        state <= MEMORY;
                    else if (writeback_instruction)
                        state <= WRITEBACK;
                    else
                        state <= FETCH;

                MEMORY:
                    if (writeback_instruction)
                        state <= WRITEBACK;
                    else
                        state <= FETCH;

                WRITEBACK:
                    state <= FETCH;

                HALTED:
                    state <= HALTED;

                default:
                    state <= FETCH;

            endcase
        end
    end

    always @(*) begin
        instruction_read = 1'b0;
        decode_enable = 1'b0;
        execute_enable = 1'b0;
        memory_enable = 1'b0;
        writeback_enable = 1'b0;
        halted = 1'b0;

        case (state)

            FETCH: begin
                instruction_read = 1'b1;
            end

            DECODE: begin
                decode_enable = 1'b1;
            end

            EXECUTE: begin
                execute_enable = 1'b1;
            end

            MEMORY: begin
                memory_enable = 1'b1;
            end

            WRITEBACK: begin
                writeback_enable = 1'b1;
            end

            HALTED: begin
                halted = 1'b1;
            end

        endcase
    end

endmodule
