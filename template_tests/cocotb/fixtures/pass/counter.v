`default_nettype none

module counter #(
    parameter WIDTH = 4
) (
    input  wire                 clk,
    input  wire                 rst_n,
    input  wire                 enable,
    output reg  [WIDTH-1:0]     count
);

always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        count <= {WIDTH{1'b0}};
    else if (enable)
        count <= count + {{(WIDTH-1){1'b0}}, 1'b1};
end

endmodule

`default_nettype wire
