`timescale 1ns / 1ps

module tb_riscv_core;

    reg clk;
    reg rst;
    integer i;

    rv_sc uut (
        .clk(clk),
        .rst(rst)
    );

    always begin
        #5 clk = ~clk;
    end

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb_riscv_core);
    end

    initial begin
        clk = 0;
        rst = 1;

        // 清空 IMEM / DMEM / REGFILE，避免 GTKWave 中出现大量 X
        for (i = 0; i < 1024; i = i + 1) begin
            uut.IMEM.RAM[i] = 32'h00000013; // nop: addi x0, x0, 0
            uut.DMEM.RAM[i] = 32'b0;
        end

        for (i = 0; i < 32; i = i + 1) begin
            uut.REGFILE.REG[i] = 32'b0;
        end

        // 加载测试程序
        $readmemh("program.hex", uut.IMEM.RAM);

        // 复位两个时钟周期左右
        #22;
        rst = 0;

        // 运行足够长时间
        #300;

        $display("======= 仿真结束！寄存器最终状态如下： =======");
        $display("x1  = %d", uut.REGFILE.REG[1]);
        $display("x2  = %d", uut.REGFILE.REG[2]);
        $display("x5  sub  = %d", uut.REGFILE.REG[5]);
        $display("x6  and  = %d", uut.REGFILE.REG[6]);
        $display("x7  or   = %d", uut.REGFILE.REG[7]);
        $display("x8  xor  = %d", uut.REGFILE.REG[8]);
        $display("x9  slt true  = %d", uut.REGFILE.REG[9]);
        $display("x10 slt false = %d", uut.REGFILE.REG[10]);
        $display("x11 slli = %d", uut.REGFILE.REG[11]);
        $display("x12 srli = %d", uut.REGFILE.REG[12]);
        $display("x13 -16  = %0d", $signed(uut.REGFILE.REG[13]));
        $display("x14 srai = %0d", $signed(uut.REGFILE.REG[14]));
        $display("x15 beq not taken = %d", uut.REGFILE.REG[15]);
        $display("x16 beq skipped   = %d", uut.REGFILE.REG[16]);
        $display("x17 jal return    = %d", uut.REGFILE.REG[17]);
        $display("x18 jal skipped   = %d", uut.REGFILE.REG[18]);
        $display("x19 lui  = %h", uut.REGFILE.REG[19]);
        $display("DMEM[0] = %d", uut.DMEM.RAM[0]);
        $display("x20 lw  = %d", uut.REGFILE.REG[20]);
        $display("==============================================");

        $finish;
    end

endmodule