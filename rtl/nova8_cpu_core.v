
module nova8_cpu_core #(
    parameter PROGRAM_FILE = ""
) (
    input wire clk,
    input wire reset,
    input wire clock_enable,
    output wire [7:0] pc,
    output wire halted
);

    wire [15:0] instruction;
    reg [15:0] instruction_register;

    wire [3:0] opcode;
    wire [2:0] rd, rs, rt;
    wire [7:0] immediate;
    wire [7:0] memory_address;
    wire [7:0] jump_address;

    wire [2:0] alu_opcode;
    wire reg_write, mem_read, mem_write;
    wire alu_source, jump, branch_zero;
    wire flags_write, halt_instruction;

    wire instruction_read;
    wire decode_enable;
    wire execute_enable;
    wire memory_enable;
    wire writeback_enable;
    wire [2:0] controller_state;

    wire [2:0] read_address_a, read_address_b;
    wire [7:0] read_data_a, read_data_b;
    wire [7:0] register_write_data;

    wire [7:0] alu_b;
    wire [7:0] alu_result;
    wire alu_carry, alu_zero;

    wire zero_flag, carry_flag;
    wire [7:0] memory_read_data;
    wire pc_jump;

    nova8_program_counter_ce program_counter (
        .clk(clk),
        .reset(reset),
        .clock_enable(clock_enable),
        .enable(instruction_read),
        .jump(pc_jump),
        .jump_address(jump_address),
        .pc(pc)
    );

    nova8_instruction_memory #(
        .PROGRAM_FILE(PROGRAM_FILE)
    ) instruction_memory (
        .address(pc),
        .instruction(instruction)
    );

    always @(posedge clk) begin
        if (reset)
            instruction_register <= 16'h0000;
        else if (clock_enable && instruction_read)
            instruction_register <= instruction;
    end

    nova8_instruction_decoder decoder (
        .instruction(instruction_register),
        .opcode(opcode),
        .rd(rd),
        .rs(rs),
        .rt(rt),
        .immediate(immediate),
        .memory_address(memory_address),
        .jump_address(jump_address)
    );

    nova8_control_unit control_unit (
        .opcode(opcode),
        .alu_opcode(alu_opcode),
        .reg_write(reg_write),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .alu_source(alu_source),
        .jump(jump),
        .branch_zero(branch_zero),
        .flags_write(flags_write),
        .halt(halt_instruction)
    );

    nova8_cpu_controller_ce cpu_controller (
        .clk(clk),
        .reset(reset),
        .clock_enable(clock_enable),
        .halt_instruction(halt_instruction),
        .memory_instruction(mem_read | mem_write),
        .writeback_instruction(reg_write),
        .instruction_read(instruction_read),
        .decode_enable(decode_enable),
        .execute_enable(execute_enable),
        .memory_enable(memory_enable),
        .writeback_enable(writeback_enable),
        .halted(halted),
        .state(controller_state)
    );

    assign read_address_a = (opcode == 4'h9) ? rd : rs;
    assign read_address_b = (opcode == 4'hA) ? rs : rt;

    nova8_register_file_ce register_file (
        .clk(clk),
        .reset(reset),
        .clock_enable(clock_enable),
        .write_enable(writeback_enable & reg_write),
        .write_address(rd),
        .write_data(register_write_data),
        .read_address_a(read_address_a),
        .read_address_b(read_address_b),
        .read_data_a(read_data_a),
        .read_data_b(read_data_b)
    );

    nova8_alu_mux alu_input_mux (
        .register_data(read_data_b),
        .immediate_data(immediate),
        .select_immediate(alu_source),
        .alu_input(alu_b)
    );

    nova8_alu alu (
        .a(read_data_a),
        .b(alu_b),
        .opcode(alu_opcode),
        .result(alu_result),
        .carry(alu_carry),
        .zero(alu_zero)
    );

    nova8_status_register_ce status_register (
        .clk(clk),
        .reset(reset),
        .clock_enable(clock_enable),
        .write_enable(execute_enable & flags_write),
        .zero_in(alu_zero),
        .carry_in(alu_carry),
        .zero_flag(zero_flag),
        .carry_flag(carry_flag)
    );

    nova8_data_memory_ce data_memory (
        .clk(clk),
        .reset(reset),
        .clock_enable(clock_enable),
        .write_enable(memory_enable & mem_write),
        .address(memory_address),
        .write_data(read_data_a),
        .read_data(memory_read_data)
    );

    nova8_writeback_mux writeback_mux (
        .alu_result(alu_result),
        .memory_data(memory_read_data),
        .select_memory(mem_read),
        .writeback_data(register_write_data)
    );

    assign pc_jump = execute_enable &
                     (jump | (branch_zero & zero_flag));

endmodule
