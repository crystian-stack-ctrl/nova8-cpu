
module nova8_cpu #(
    parameter PROGRAM_FILE = ""
) (
    input wire clk,
    input wire reset,
    output wire [7:0] pc,
    output wire halted
);

    // Instruction signals
    wire [15:0] instruction;
    reg [15:0] instruction_register;

    // Decoded instruction fields
    wire [3:0] opcode;
    wire [2:0] rd, rs, rt;
    wire [7:0] immediate;
    wire [7:0] memory_address;
    wire [7:0] jump_address;

    // Control unit signals
    wire [2:0] alu_opcode;
    wire reg_write, mem_read, mem_write;
    wire alu_source, jump, branch_zero;
    wire flags_write, halt_instruction;

    // CPU controller signals
    wire instruction_read;
    wire decode_enable;
    wire execute_enable;
    wire memory_enable;
    wire writeback_enable;
    wire [2:0] controller_state;

    // Register file signals
    wire [2:0] read_address_a, read_address_b;
    wire [7:0] read_data_a, read_data_b;
    wire [7:0] register_write_data;

    // ALU signals
    wire [7:0] alu_b;
    wire [7:0] alu_result;
    wire alu_carry, alu_zero;

    // Status flags
    wire zero_flag, carry_flag;

    // Data memory signals
    wire [7:0] memory_read_data;

    // Program counter control
    wire pc_jump;

    // Program counter
    nova8_program_counter program_counter (
        .clk(clk),
        .reset(reset),
        .enable(instruction_read),
        .jump(pc_jump),
        .jump_address(jump_address),
        .pc(pc)
    );

    // Instruction memory with optional external program file
    nova8_instruction_memory #(
        .PROGRAM_FILE(PROGRAM_FILE)
    ) instruction_memory (
        .address(pc),
        .instruction(instruction)
    );

    // Instruction register
    always @(posedge clk) begin
        if (reset)
            instruction_register <= 16'h0000;
        else if (instruction_read)
            instruction_register <= instruction;
    end

    // Instruction decoder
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

    // Control unit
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

    // CPU controller
    nova8_cpu_controller cpu_controller (
        .clk(clk),
        .reset(reset),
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

    // Register read address selection
    // STORE reads its source register from RD.
    // MOV reads its source register from RS.
    assign read_address_a = (opcode == 4'h9) ? rd : rs;
    assign read_address_b = (opcode == 4'hA) ? rs : rt;

    // Register file
    nova8_register_file register_file (
        .clk(clk),
        .reset(reset),
        .write_enable(writeback_enable & reg_write),
        .write_address(rd),
        .write_data(register_write_data),
        .read_address_a(read_address_a),
        .read_address_b(read_address_b),
        .read_data_a(read_data_a),
        .read_data_b(read_data_b)
    );

    // ALU input multiplexer
    nova8_alu_mux alu_input_mux (
        .register_data(read_data_b),
        .immediate_data(immediate),
        .select_immediate(alu_source),
        .alu_input(alu_b)
    );

    // Arithmetic Logic Unit
    nova8_alu alu (
        .a(read_data_a),
        .b(alu_b),
        .opcode(alu_opcode),
        .result(alu_result),
        .carry(alu_carry),
        .zero(alu_zero)
    );

    // Status register
    nova8_status_register status_register (
        .clk(clk),
        .reset(reset),
        .write_enable(execute_enable & flags_write),
        .zero_in(alu_zero),
        .carry_in(alu_carry),
        .zero_flag(zero_flag),
        .carry_flag(carry_flag)
    );

    // Data memory
    nova8_data_memory data_memory (
        .clk(clk),
        .write_enable(memory_enable & mem_write),
        .address(memory_address),
        .write_data(read_data_a),
        .read_data(memory_read_data)
    );

    // Writeback multiplexer
    nova8_writeback_mux writeback_mux (
        .alu_result(alu_result),
        .memory_data(memory_read_data),
        .select_memory(mem_read),
        .writeback_data(register_write_data)
    );

    // Jump and conditional branch control
    assign pc_jump = execute_enable &
                     (jump | (branch_zero & zero_flag));

endmodule

