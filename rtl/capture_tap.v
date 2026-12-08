// 单拍输入探针，供台架确认采集链路的采样沿。
module capture_tap (
    input wire clk,
    input wire rst,
    input wire enable,
    input wire [7:0] value,
    output reg [7:0] last_value
);
    always @(posedge clk) begin
        if (rst)
            last_value <= 0;
        else if (enable)
            last_value <= value;
    end
endmodule
