module alu (
    input  wire [31:0] SrcA,        // 操作数 A
    input  wire [31:0] SrcB,        // 操作数 B
    input  wire [3:0]  ALUControl,  // ALU 控制信号
    output reg  [31:0] ALUResult,   // 运算结果
    output wire        Zero         // 用于 beq 指令的零标志位 [cite: 76, 208]
);

    // 零标志位：当结果为 0 时输出 1 [cite: 208]
    assign Zero = (ALUResult == 32'b0);

    always @(*) begin
        case (ALUControl)
            4'b0000: ALUResult = SrcA + SrcB;                      // 加法 (add, addi, lw, sw) [cite: 26, 117]
            4'b0001: ALUResult = SrcA - SrcB;                      // 减法 (sub) [cite: 26]
            4'b0010: ALUResult = SrcA & SrcB;                      // 按位与 (and, andi) [cite: 26]
            4'b0011: ALUResult = SrcA | SrcB;                      // 按位或 (or, ori) [cite: 26]
            4'b0100: ALUResult = SrcA ^ SrcB;                      // 按位异或 (xor, xori) [cite: 26]
            4'b0101: ALUResult = SrcA << SrcB[4:0];                // 逻辑左移 (sll, slli) [cite: 26, 224]
            4'b0110: ALUResult = SrcA >> SrcB[4:0];                // 逻辑右移 (srl, srli) [cite: 26, 224]
            4'b0111: ALUResult = $signed(SrcA) >>> SrcB[4:0];      // 算术右移 (sra, srai) [cite: 26, 224]
            4'b1000: ALUResult = ($signed(SrcA) < $signed(SrcB)) ? 32'b1 : 32'b0;   // 有符号比较 (slt, slti) [cite: 26, 225]
            4'b1001: ALUResult = (SrcA < SrcB) ? 32'b1 : 32'b0;    // 无符号比较 (sltu, sltiu) [cite: 26, 225]
            default: ALUResult = 32'b0;
        endcase
    end

endmodule