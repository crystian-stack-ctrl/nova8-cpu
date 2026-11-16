`timescale 1ns/1ps

module address_mux_tb;

    reg [7:0] register_address;
    reg [7:0] immediate_address;
    reg select_immediate;

    wire [7:0] memory_address;

    nova8_address_mux uut (
        .register_address(register_address),
        .immediate_address(immediate_address),
        .select_immediate(select_immediate),
        .memory_address(memory_address)
    );

    initial begin

        $dumpfile("address_mux.vcd");
        $dumpvars(0, address_mux_tb);

        register_address = 8'h20;
        immediate_address = 8'h80;

        // Select register address
        select_immediate = 0;
        #2;

        if (memory_address !== 8'h20)
            $fatal(1, "Register address selection failed");

        // Select immediate address
        select_immediate = 1;
        #2;

        if (memory_address !== 8'h80)
            $fatal(1, "Immediate address selection failed");

        $display("--------------------------------");
        $display("ALL ADDRESS MUX TESTS PASSED!");
        $display("--------------------------------");

        $finish;

    end

endmodule