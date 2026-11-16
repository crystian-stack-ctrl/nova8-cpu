
module nova8_alu_mux (
    input wire [7:0] register_data,
    input wire [7:0] immediate_data,
    input wire select_immediate,

    output wire [7:0] alu_input
);

    assign alu_input = select_immediate
                     ? immediate_data
                     : register_data;

endmodule
