module nova8_writeback_mux (
    input wire [7:0] alu_result,
    input wire [7:0] memory_data,
    input wire select_memory,

    output wire [7:0] writeback_data
);

    assign writeback_data = select_memory
                          ? memory_data
                          : alu_result;

endmodule