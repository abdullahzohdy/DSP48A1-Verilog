module addorsub (
    input [17 : 0] in1,
    input [17 : 0] in2,
    input sel,
    output reg [17 : 0] result
);

always @(*) begin
    if (sel) begin
        result = in2 - in1;
    end
    else begin
        result = in1 + in2;
    end
end  
endmodule