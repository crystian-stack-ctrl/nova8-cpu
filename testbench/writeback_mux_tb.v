`timescale 1ns/1ps

module writeback_mux_tb;

    reg [7:0] alu_result;
    reg [7:0] memory_data;
    reg select_memory;

    wire [7:0] writeback_data;

    nova8_writeback_mux uut (
        .alu_result(alu_result),
        .memory_data(memory_data),
        .select_memory(select_memory),
        .writeback_data(writeback_data)
    );

    initial begin

        $dumpfile("writeback_mux.vcd");
        $dumpvars(0, writeback_mux_tb);

        alu_result = 8'h25;
        memory_data = 8'hA5;

        // Select ALU result
        select_memory = 0;
        #2;

        if (writeback_data !== 8'h25)
            $fatal(1, "ALU selection failed");

        // Select memory data
        select_memory = 1;
        #2;

        if (writeback_data !== 8'hA5)
            $fatal(1, "Memory selection failed");

        $display("--------------------------------");
        $display("ALL WRITEBACK MUX TESTS PASSED!");
        $display("--------------------------------");

        $finish;

    end

endmodule