module rv_sc (
    input wire clk,
    input wire rst // 保持命名一致性 [cite: 366, 398]
);

    // --- 连线声明 ---
    wire [31:0] pc_next, pc_plus4, pc_target;
    reg  [31:0] pc_reg;
    wire [31:0] instr;
    
    wire [31:0] src_a, src_b, write_data, alu_out;
    wire [31:0] imm_ext;
    wire [31:0] read_data, result;
    
    // 控制信号
    wire rf_we, sel_alu_src_b, dmem_we, branch, jump, zero;
    wire [2:0] sel_ext;
    wire [1:0] sel_result;
    wire [3:0] alu_control;

    // --- PC 更新逻辑 (时序逻辑) --- [cite: 96, 101]
    always @(posedge clk) begin
        if (rst) begin
            pc_reg <= 32'b0; // 复位清零 [cite: 101]
        end else begin
            pc_reg <= pc_next;
        end
    end

    // PC 计算组合路径 [cite: 81]
    assign pc_plus4  = pc_reg + 32'd4;
    assign pc_target = pc_reg + imm_ext;
    assign pc_next   = (jump || (branch && zero)) ? pc_target : pc_plus4; // 分支及跳转选择 [cite: 205, 209]

    // --- 1. 例化指令存储器 (IMEM) --- [cite: 416]
    // 手册要求：实例名必须为 IMEM [cite: 416]
    my_mem #( .MEM_DEPTH(1024) ) IMEM (
        .clk(clk),
        .WE (1'b0), // 指令存储器只读
        .A  (pc_reg),
        .WD (32'b0),
        .RD (instr)
    );

    // --- 2. 例化寄存器堆 (REGFILE) --- [cite: 403]
    // 手册要求：实例名必须为 REGFILE [cite: 403]
    my_reg REGFILE (
    .clk(clk),
    .rst(rst),
    .WE (rf_we),
    .A1 (instr[19:15]),
    .A2 (instr[24:20]),
    .A3 (instr[11:7]),
    .WD (result),
    .RD1(src_a),
    .RD2(write_data)
);

    // --- 3. 例化控制器 (Controller) ---
    controller CTRL (
        .op           (instr[6:0]),
        .funct3       (instr[14:12]),
        .funct7b5     (instr[30]),
        .rf_we        (rf_we),
        .sel_ext      (sel_ext),
        .sel_alu_src_b(sel_alu_src_b),
        .dmem_we      (dmem_we),
        .sel_result   (sel_result),
        .branch       (branch),
        .jump         (jump),
        .alu_control  (alu_control)
    );

    // --- 4. 例化符号扩展器 (Sign Extender) ---
    sign_ext EXT (
        .Instr  (instr[31:7]),
        .ImmSrc (sel_ext),
        .ImmExt (imm_ext)
    );

    // ALU 输入选择选择器 (Mux) [cite: 82]
    assign src_b = sel_alu_src_b ? imm_ext : write_data;

    // --- 5. 例化算术逻辑单元 (ALU) ---
    alu ALU_CORE (
        .SrcA      (src_a),
        .SrcB      (src_b),
        .ALUControl(alu_control),
        .ALUResult (alu_out),
        .Zero      (zero)
    );

    // --- 6. 例化数据存储器 (DMEM) --- [cite: 409]
    // 手册要求：实例名必须为 DMEM [cite: 409]
    my_mem #( .MEM_DEPTH(1024) ) DMEM (
        .clk(clk),
        .WE (dmem_we),
        .A  (alu_out),
        .WD (write_data),
        .RD (read_data)
    );

    // 写回数据选择器 (支持 lw, R/I运算, jal跳转, lui加载) [cite: 198, 214]
    assign result = (sel_result == 2'b00) ? alu_out :
                    (sel_result == 2'b01) ? read_data :
                    (sel_result == 2'b10) ? pc_plus4 :  // jal 保存返回地址 [cite: 214]
                    (sel_result == 2'b11) ? imm_ext :   // lui 加载高位立即数
                    32'b0;

endmodule