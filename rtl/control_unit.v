
module nova8_control_unit (
    input wire [3:0] opcode,

    output reg [2:0] alu_opcode,
    output reg reg_write,
    output reg mem_read,
    output reg mem_write,
    output reg alu_source,
    output reg jump,
    output reg branch_zero,
    output reg halt,
    output reg flags_write
);

    always @(*) begin

        // Default control signals
        alu_opcode = 3'b110;
        reg_write = 1'b0;
        mem_read = 1'b0;
        mem_write = 1'b0;
        alu_source = 1'b0;
        jump = 1'b0;
        branch_zero = 1'b0;
        halt = 1'b0;
        flags_write = 1'b0;

        case (opcode)

            4'h0: begin
                // NOP
            end

            4'h1: begin
                // ADD
                alu_opcode = 3'b000;
                reg_write = 1'b1;
                flags_write = 1'b1;
            end

            4'h2: begin
                // SUB
                alu_opcode = 3'b001;
                reg_write = 1'b1;
                flags_write = 1'b1;
            end

            4'h3: begin
                // AND
                alu_opcode = 3'b010;
                reg_write = 1'b1;
                flags_write = 1'b1;
            end

            4'h4: begin
                // OR
                alu_opcode = 3'b011;
                reg_write = 1'b1;
                flags_write = 1'b1;
            end

            4'h5: begin
                // XOR
                alu_opcode = 3'b100;
                reg_write = 1'b1;
                flags_write = 1'b1;
            end

            4'h6: begin
                // NOT
                alu_opcode = 3'b101;
                reg_write = 1'b1;
                flags_write = 1'b1;
            end

            4'h7: begin
                // LDI
                alu_opcode = 3'b110;
                reg_write = 1'b1;
                alu_source = 1'b1;
            end

            4'h8: begin
                // LOAD
                mem_read = 1'b1;
                reg_write = 1'b1;
            end

            4'h9: begin
                // STORE
                mem_write = 1'b1;
            end

            4'hA: begin
                // MOV
                alu_opcode = 3'b110;
                reg_write = 1'b1;
            end

            4'hB: begin
                // JMP
                jump = 1'b1;
            end

            4'hC: begin
                // JZ
                branch_zero = 1'b1;
            end

            4'hD: begin
                // CMP: update flags without writing a register
                alu_opcode = 3'b001;
                flags_write = 1'b1;
            end

            4'hF: begin
                // HALT
                halt = 1'b1;
            end

            default: begin
                // Unsupported opcode: no operation
            end

        endcase

    end

endmodule

