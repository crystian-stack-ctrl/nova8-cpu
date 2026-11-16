
module nova8_instruction_memory #(
    parameter PROGRAM_FILE = ""
) (
    input wire [7:0] address,
    output wire [15:0] instruction
);

    // 256 locations, each storing a 16-bit instruction
    reg [15:0] memory [0:255];

    integer i;

    // Initialize memory and optionally load an external program
    initial begin
        for (i = 0; i < 256; i = i + 1) begin
            memory[i] = 16'h0000;
        end

        if (PROGRAM_FILE != "") begin
            $readmemh(PROGRAM_FILE, memory);
        end
    end

    // Read instruction at the selected address
    assign instruction = memory[address];

endmodule
