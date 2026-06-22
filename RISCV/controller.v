module controller (
    input  wire [6:0] op,
    input  wire [2:0] funct3,
    input  wire       funct7b5,

    output wire       rf_we,
    output wire [2:0] sel_ext,
    output wire       sel_alu_src_b,
    output wire       dmem_we,
    output wire [1:0] sel_result,
    output wire       branch,
    output wire       jump,
    output reg  [3:0] alu_control
);

    reg [1:0] alu_op;
    reg [10:0] controls;

    assign {
        rf_we,
        sel_ext,
        sel_alu_src_b,
        dmem_we,
        sel_result,
        branch,
        jump
    } = controls;

    // 主控制译码
    always @(*) begin
        case (op)
            7'b0000011: controls = 11'b1_000_1_0_01_0_0; // lw
            7'b0100011: controls = 11'b0_001_1_1_00_0_0; // sw
            7'b0110011: controls = 11'b1_000_0_0_00_0_0; // R-type
            7'b0010011: controls = 11'b1_000_1_0_00_0_0; // I-type ALU
            7'b1100011: controls = 11'b0_010_0_0_00_1_0; // beq
            7'b1101111: controls = 11'b1_011_0_0_10_0_1; // jal
            7'b0110111: controls = 11'b1_100_0_0_11_0_0; // lui
            default:    controls = 11'b0_000_0_0_00_0_0;
        endcase
    end

    // ALU 操作类型粗分类
    always @(*) begin
        case (op)
            7'b0000011: alu_op = 2'b00; // lw: add
            7'b0100011: alu_op = 2'b00; // sw: add
            7'b0110111: alu_op = 2'b00; // lui
            7'b0110011: alu_op = 2'b01; // R-type
            7'b0010011: alu_op = 2'b10; // I-type ALU
            7'b1100011: alu_op = 2'b11; // branch: sub
            default:    alu_op = 2'b00;
        endcase
    end

    // ALU 控制译码
    always @(*) begin
        casez ({alu_op, funct3})
            5'b00_???: alu_control = 4'b0000; // add: lw/sw/lui
            5'b11_???: alu_control = 4'b0001; // sub: beq

            // R-type
            5'b01_000: alu_control = funct7b5 ? 4'b0001 : 4'b0000; // sub/add
            5'b01_111: alu_control = 4'b0010; // and
            5'b01_110: alu_control = 4'b0011; // or
            5'b01_100: alu_control = 4'b0100; // xor
            5'b01_001: alu_control = 4'b0101; // sll
            5'b01_101: alu_control = funct7b5 ? 4'b0111 : 4'b0110; // sra/srl
            5'b01_010: alu_control = 4'b1000; // slt
            5'b01_011: alu_control = 4'b1001; // sltu

            // I-type ALU
            5'b10_000: alu_control = 4'b0000; // addi
            5'b10_111: alu_control = 4'b0010; // andi
            5'b10_110: alu_control = 4'b0011; // ori
            5'b10_100: alu_control = 4'b0100; // xori
            5'b10_001: alu_control = 4'b0101; // slli
            5'b10_101: alu_control = funct7b5 ? 4'b0111 : 4'b0110; // srai/srli
            5'b10_010: alu_control = 4'b1000; // slti
            5'b10_011: alu_control = 4'b1001; // sltiu

            default:   alu_control = 4'b0000;
        endcase
    end

endmodule