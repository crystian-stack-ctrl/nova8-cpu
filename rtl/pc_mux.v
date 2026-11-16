module nova8_pc_mux (
    input wire [7:0] sequential_address,
    input wire [7:0] jump_address,
    input wire jump_enable,

    output wire [7:0] next_address
);

    assign next_address = jump_enable
                        ? jump_address
                        : sequential_address;

endmodule