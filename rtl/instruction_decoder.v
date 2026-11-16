
module nova8_instruction_decoder (
    input wire [15:0] instruction,

    output wire [3:0] opcode,
    output wire [2:0] rd,
    output wire [2:0] rs,
    output wire [2:0] rt,
    output wire [7:0] immediate,
    output wire [7:0] memory_address,
    output wire [7:0] jump_address
);

    assign opcode = instruction[15:12];

    assign rd = instruction[11:9];

    assign rs = instruction[8:6];

    assign rt = instruction[5:3];

    assign immediate = instruction[7:0];

    assign memory_address = instruction[7:0];

    assign jump_address = instruction[7:0];

endmodule

