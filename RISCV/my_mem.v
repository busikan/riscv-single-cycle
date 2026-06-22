module my_mem #(
    parameter MEM_DEPTH = 1024 // 默认大小，可在顶层例化时修改 [cite: 92]
)(
    input  wire        clk,
    input  wire        WE,     // 写使能信号 [cite: 144]
    input  wire [31:0] A,      // 字节地址输入 [cite: 98]
    input  wire [31:0] WD,     // 写数据输入
    output wire [31:0] RD      // 读数据输出
);

    // 手册硬性要求：内部数组名必须叫 RAM [cite: 390]
    reg [31:0] RAM [0:MEM_DEPTH-1];

    // 组合逻辑读：将输入的字节地址除以 4（右移 2 位）转为字索引 [cite: 93]
    assign RD = RAM[A[31:2]];

    // 同步时序写：在时钟上升沿，若写使能有效则写入数据
    always @(posedge clk) begin
        if (WE) begin
            RAM[A[31:2]] <= WD;
        end
    end

endmodule