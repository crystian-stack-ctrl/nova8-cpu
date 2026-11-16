
`timescale 1ns/1ps

module alu_tb;

    reg [7:0] a, b;
    reg [2:0] opcode;

    wire [7:0] result;
    wire carry, zero;

    nova8_alu uut (
        .a(a),
        .b(b),
        .opcode(opcode),
        .result(result),
        .carry(carry),
        .zero(zero)
    );

    initial begin

        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);

        // ADD
        a = 10; b = 5; opcode = 3'b000;
        #10;
        if (result !== 15) $fatal(1, "ADD failed");

        // SUB
        a = 20; b = 8; opcode = 3'b001;
        #10;
        if (result !== 12) $fatal(1, "SUB failed");

        // AND
        a = 8'hF0; b = 8'h0F; opcode = 3'b010;
        #10;
        if (result !== 8'h00) $fatal(1, "AND failed");

        // OR
        a = 8'hF0; b = 8'h0F; opcode = 3'b011;
        #10;
        if (result !== 8'hFF) $fatal(1, "OR failed");

        // XOR
        a = 8'hAA; b = 8'hFF; opcode = 3'b100;
        #10;
        if (result !== 8'h55) $fatal(1, "XOR failed");

        // NOT
        a = 8'h55; b = 0; opcode = 3'b101;
        #10;
        if (result !== 8'hAA) $fatal(1, "NOT failed");

        // PASS B
        a = 0; b = 8'h42; opcode = 3'b110;
        #10;
        if (result !== 8'h42) $fatal(1, "PASS B failed");

        // SHIFT LEFT
        a = 8'h81; b = 0; opcode = 3'b111;
        #10;
        if (result !== 8'h02 || carry !== 1'b1)
            $fatal(1, "SHIFT LEFT failed");

        $display("--------------------------------");
        $display("ALL NOVA-8 ALU TESTS PASSED!");
        $display("--------------------------------");

        $finish;

    end

endmodule
