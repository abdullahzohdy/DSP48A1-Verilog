module dff_en_asyn #(
    parameter WIDTH = 18 // Data bus width
)(
    input  wire             clk,
    input  wire             rst,  // Active-high reset
    input  wire             en,   // Clock enable
    input  wire [WIDTH-1:0] d,    // Data input
    output reg  [WIDTH-1:0] q     // Data output
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            q <= {WIDTH{1'b0}};
        end
        else if (en) begin
            q <= d;
        end
    end

endmodule