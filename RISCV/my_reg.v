module my_reg (
    input clk, rst, WE,
    input [4:0] A1, A2, A3, // A1, A2 为读寄存器号，A3 为写寄存器号
    input [31:0] WD,        // 写数据
    output [31:0] RD1, RD2  // 读数据
);
    reg [31:0] REG [0:31];

    // 读逻辑 (x0 永远为 0)
    assign RD1 = (A1 == 5'b0) ? 32'b0 : REG[A1];
    assign RD2 = (A2 == 5'b0) ? 32'b0 : REG[A2];

    // 写逻辑
    always @(posedge clk) begin
        if (WE && (A3 != 5'b0)) begin
            REG[A3] <= WD;
        end
    end
endmodule