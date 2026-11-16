
`timescale 1ns/1ps

module register_file_tb;

    reg clk;
    reg reset;

    reg write_enable;
    reg [2:0] write_address;
    reg [7:0] write_data;

    reg [2:0] read_address_a;
    reg [2:0] read_address_b;

    wire [7:0] read_data_a;
    wire [7:0] read_data_b;

    nova8_register_file uut (
        .clk(clk),
        .reset(reset),
        .write_enable(write_enable),
        .write_address(write_address),
        .write_data(write_data),
        .read_address_a(read_address_a),
        .read_address_b(read_address_b),
        .read_data_a(read_data_a),
        .read_data_b(read_data_b)
    );

    // 10 ns clock period
    always #5 clk = ~clk;

    initial begin

        $dumpfile("register_file.vcd");
        $dumpvars(0, register_file_tb);

        clk = 0;
        reset = 1;
        write_enable = 0;
        write_address = 0;
        write_data = 0;
        read_address_a = 0;
        read_address_b = 0;

        // Reset registers
        #10;
        reset = 0;

        // Write 0x25 into R1
        write_enable = 1;
        write_address = 1;
        write_data = 8'h25;
        #10;

        // Write 0x50 into R2
        write_address = 2;
        write_data = 8'h50;
        #10;

        // Read R1 and R2 simultaneously
        write_enable = 0;
        read_address_a = 1;
        read_address_b = 2;
        #2;

        if (read_data_a !== 8'h25)
            $fatal(1, "R1 read failed");

        if (read_data_b !== 8'h50)
            $fatal(1, "R2 read failed");

        // Test another register
        write_enable = 1;
        write_address = 7;
        write_data = 8'hAB;
        #10;

        write_enable = 0;
        read_address_a = 7;
        #2;

        if (read_data_a !== 8'hAB)
            $fatal(1, "R7 read failed");

        $display("--------------------------------");
        $display("ALL REGISTER FILE TESTS PASSED!");
        $display("--------------------------------");

        $finish;

    end

endmodule
