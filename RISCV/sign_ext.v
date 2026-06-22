module sign_ext (
    input  wire [31:7]  Instr,   // 传入指令的第 31 到第 7 位 [cite: 72]
    input  wire [2:0]   ImmSrc,  // 立即数类型选择信号 (由控制器给出)
    output reg  [31:0]  ImmExt   // 扩展后的 32 位立即数 [cite: 110]
);

    always @(*) begin
        case (ImmSrc)
            3'b000:  ImmExt = {{20{Instr[31]}}, Instr[31:20]}; // I-type (addi, lw 等) [cite: 22, 26]
            3'b001:  ImmExt = {{20{Instr[31]}}, Instr[31:25], Instr[11:7]}; // S-type (sw) [cite: 22, 26]
            3'b010:  ImmExt = {{20{Instr[31]}}, Instr[7], Instr[30:25], Instr[11:8], 1'b0}; // B-type (beq) [cite: 22, 26]
            3'b011:  ImmExt = {{12{Instr[31]}}, Instr[19:12], Instr[20], Instr[30:21], 1'b0}; // J-type (jal) [cite: 22, 26]
            3'b100:  ImmExt = {Instr[31:12], 12'b0}; // U-type (lui) [cite: 22, 26]
            default: ImmExt = 32'b0;
        endcase
    end

endmodule