
module nova8_alu (
    input wire [7:0] a,
    input wire [7:0] b,
    input wire [2:0] opcode,

    output reg [7:0] result,
    output reg carry,
    output wire zero
);

    reg [8:0] temp;

    always @(*) begin
        result = 8'b0;
        carry = 1'b0;
        temp = 9'b0;

        case (opcode)

            3'b000: begin
                // ADD
                temp = {1'b0, a} + {1'b0, b};
                result = temp[7:0];
                carry = temp[8];
            end

            3'b001: begin
                // SUB: carry means no borrow
                temp = {1'b0, a} - {1'b0, b};
                result = temp[7:0];
                carry = ~temp[8];
            end

            3'b010: result = a & b;
            3'b011: result = a | b;
            3'b100: result = a ^ b;
            3'b101: result = ~a;
            3'b110: result = b;

            3'b111: begin
                // SHIFT LEFT
                result = a << 1;
                carry = a[7];
            end

            default: result = 8'b0;

        endcase
    end

    assign zero = (result == 8'b0);

endmodule
