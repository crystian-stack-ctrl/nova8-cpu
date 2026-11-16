
`timescale 1ns/1ps

module control_unit_tb;

    reg [3:0] opcode;

    wire [2:0] alu_opcode;
    wire reg_write;
    wire mem_read;
    wire mem_write;
    wire alu_source;
    wire jump;
    wire branch_zero;
    wire halt;
    wire flags_write;

    nova8_control_unit uut (
        .opcode(opcode),
        .alu_opcode(alu_opcode),
        .reg_write(reg_write),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .alu_source(alu_source),
        .jump(jump),
        .branch_zero(branch_zero),
        .halt(halt),
        .flags_write(flags_write)
    );

    initial begin

        $dumpfile("control_unit.vcd");
        $dumpvars(0, control_unit_tb);

        // ADD
        opcode = 4'h1;
        #2;
        if (alu_opcode !== 3'b000 || reg_write !== 1'b1 || flags_write !== 1'b1)
            $fatal(1, "ADD decoding failed");

        // SUB
        opcode = 4'h2;
        #2;
        if (alu_opcode !== 3'b001 || reg_write !== 1'b1 || flags_write !== 1'b1)
            $fatal(1, "SUB decoding failed");

        // AND
        opcode = 4'h3;
        #2;
        if (alu_opcode !== 3'b010 || reg_write !== 1'b1 || flags_write !== 1'b1)
            $fatal(1, "AND decoding failed");

        // OR
        opcode = 4'h4;
        #2;
        if (alu_opcode !== 3'b011 || reg_write !== 1'b1 || flags_write !== 1'b1)
            $fatal(1, "OR decoding failed");

        // XOR
        opcode = 4'h5;
        #2;
        if (alu_opcode !== 3'b100 || reg_write !== 1'b1 || flags_write !== 1'b1)
            $fatal(1, "XOR decoding failed");

        // NOT
        opcode = 4'h6;
        #2;
        if (alu_opcode !== 3'b101 || reg_write !== 1'b1 || flags_write !== 1'b1)
            $fatal(1, "NOT decoding failed");

        // LDI
        opcode = 4'h7;
        #2;
        if (reg_write !== 1'b1 || alu_source !== 1'b1 || flags_write !== 1'b0)
            $fatal(1, "LDI decoding failed");

        // LOAD
        opcode = 4'h8;
        #2;
        if (mem_read !== 1'b1 || reg_write !== 1'b1)
            $fatal(1, "LOAD decoding failed");

        // STORE
        opcode = 4'h9;
        #2;
        if (mem_write !== 1'b1)
            $fatal(1, "STORE decoding failed");

        // MOV
        opcode = 4'hA;
        #2;
        if (alu_opcode !== 3'b110 || reg_write !== 1'b1)
            $fatal(1, "MOV decoding failed");

        // JMP
        opcode = 4'hB;
        #2;
        if (jump !== 1'b1)
            $fatal(1, "JMP decoding failed");

        // JZ
        opcode = 4'hC;
        #2;
        if (branch_zero !== 1'b1)
            $fatal(1, "JZ decoding failed");

        // CMP
        opcode = 4'hD;
        #2;
        if (alu_opcode !== 3'b001 || reg_write !== 1'b0 || flags_write !== 1'b1)
            $fatal(1, "CMP decoding failed");

        // HALT
        opcode = 4'hF;
        #2;
        if (halt !== 1'b1)
            $fatal(1, "HALT decoding failed");

        $display("--------------------------------");
        $display("ALL UPDATED CONTROL UNIT TESTS PASSED!");
        $display("--------------------------------");

        $finish;

    end

endmodule
