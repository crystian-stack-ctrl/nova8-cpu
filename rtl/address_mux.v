module nova8_address_mux (
    input wire [7:0] register_address,
    input wire [7:0] immediate_address,
    input wire select_immediate,

    output wire [7:0] memory_address
);

    assign memory_address = select_immediate
                          ? immediate_address
                          : register_address;

endmodule