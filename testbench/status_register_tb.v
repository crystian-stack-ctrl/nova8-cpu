
`timescale 1ns/1ps

module status_register_tb;

    reg clk;
    reg reset;
    reg write_enable;
    reg zero_in;
    reg carry_in;

    wire zero_flag;
    wire carry_flag;

    nova8_status_register uut (
        .clk(clk),
        .reset(reset),
        .write_enable(write_enable),
        .zero_in(zero_in),
        .carry_in(carry_in),
        .zero_flag(zero_flag),
        .carry_flag(carry_flag)
    );

    always #5 clk = ~clk;

    initial begin

        $dumpfile("status_register.vcd");
        $dumpvars(0, status_register_tb);

        clk = 0;
        reset = 1;
        write_enable = 0;
        zero_in = 0;
        carry_in = 0;

        // Test reset
        #10;
        reset = 0;

        if (zero_flag !== 1'b0 || carry_flag !== 1'b0)
            $fatal(1, "Status register reset failed");

        // Write zero and carry flags
        write_enable = 1;
        zero_in = 1;
        carry_in = 1;

        #10;

        if (zero_flag !== 1'b1 || carry_flag !== 1'b1)
            $fatal(1, "Status register write failed");

        // Disable writing and change inputs
        write_enable = 0;
        zero_in = 0;
        carry_in = 0;

        #10;

        if (zero_flag !== 1'b1 || carry_flag !== 1'b1)
            $fatal(1, "Status register hold failed");

        // Write new flag values
        write_enable = 1;
        zero_in = 0;
        carry_in = 1;

        #10;

        if (zero_flag !== 1'b0 || carry_flag !== 1'b1)
            $fatal(1, "Status register update failed");

        $display("--------------------------------");
        $display("ALL STATUS REGISTER TESTS PASSED!");
        $display("--------------------------------");

        $finish;

    end

endmodule
