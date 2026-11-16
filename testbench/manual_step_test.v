
`timescale 1ns/1ps

module manual_step_test;

    reg clk = 0;
    reg reset = 1;
    reg manual_mode = 1;
    reg step_button = 0;

    wire [7:0] pc;
    wire halted;

    always #5 clk = ~clk;

    nova8_cpu_stepper #(
        .PROGRAM_FILE(""),
        .DEBOUNCE_CYCLES(3)
    ) dut (
        .clk(clk),
        .reset(reset),
        .manual_mode(manual_mode),
        .step_button(step_button),
        .pc(pc),
        .halted(halted)
    );

    task clock_cycles;
        input integer count;
        integer i;
        begin
            for (i = 0; i < count; i = i + 1) begin
                @(posedge clk);
                #1;
            end
        end
    endtask

    initial begin
        clock_cycles(2);
        reset = 0;

        clock_cycles(5);

        if (dut.processor.cpu_controller.state !== 3'd0)
            $fatal(1, "CPU did not start in FETCH");

        // First press
        step_button = 1;
        clock_cycles(12);

        if (dut.processor.cpu_controller.state !== 3'd1)
            $fatal(1, "First press did not advance exactly one state");

        // Holding the button must not cause repeated steps
        clock_cycles(8);

        if (dut.processor.cpu_controller.state !== 3'd1)
            $fatal(1, "Holding the button caused repeated steps");

        // Release the button
        step_button = 0;
        clock_cycles(12);

        // Second press
        step_button = 1;
        clock_cycles(12);

        if (dut.processor.cpu_controller.state !== 3'd2)
            $fatal(1, "Second press did not advance exactly one state");

        $display("PASS: Manual stepping test successful.");
        $finish;
    end

endmodule
