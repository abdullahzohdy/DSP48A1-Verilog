module pipeline_sel #(
    parameter REG = 1,
    parameter WIDTH = 18,
    parameter RSTTYPE = "SYNC"
) (
    input clk,
    input rst,
    input en,
    input [(WIDTH - 1) : 0] in,
    output wire [(WIDTH - 1) : 0] out
);
wire [(WIDTH - 1) : 0] in_piplined; // piplined input

generate

if (REG == 1) begin
    assign out = in_piplined;
    if (RSTTYPE == "SYNC") begin
        dff_en_syn #(WIDTH) dff_syn (clk, rst, en, in, in_piplined);
    end
    else if (RSTTYPE == "ASYNC") begin
        dff_en_asyn #(WIDTH) dff_asyn (clk, rst, en, in, in_piplined);
    end
end
else if (REG == 0) begin
    assign out = in;
    
end

endgenerate

endmodule