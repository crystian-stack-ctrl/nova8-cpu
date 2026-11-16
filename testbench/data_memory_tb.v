
`timescale 1ns/1ps

module data_memory_tb;

    reg clk;
    reg write_enable;
    reg [7:0] address;
    reg [7:0] write_data;

    wire [7:0] read_data;

    nova8_data_memory uut (
        .clk(clk),
        .write_enable(write_enable),
        .address(address),
        .write_data(write_data),
        .read_data(read_data)
    );

    always #5 clk = ~clk;

    initial begin

        $dumpfile("data_memory.vcd");
        $dumpvars(0, data_memory_tb);

        clk = 0;
        write_enable = 0;
        address = 0;
        write_data = 0;

        // Write 0x55 to address 0x10
        #2;
        address = 8'h10;
        write_data = 8'h55;
        write_enable = 1;

        #10;
        write_enable = 0;

        // Read address 0x10
        #2;
        if (read_data !== 8'h55)
            $fatal(1, "First memory write/read failed");

        // Write 0xAB to address 0x20
        address = 8'h20;
        write_data = 8'hAB;
        write_enable = 1;

        #10;
        write_enable = 0;

        // Read address 0x20
        #2;
        if (read_data !== 8'hAB)
            $fatal(1, "Second memory write/read failed");

        // Check that address 0x10 still contains 0x55
        address = 8'h10;
        #2;

        if (read_data !== 8'h55)
            $fatal(1, "Memory address isolation failed");

        $display("--------------------------------");
        $display("ALL DATA MEMORY TESTS PASSED!");
        $display("--------------------------------");

        $finish;

    end

endmodule
