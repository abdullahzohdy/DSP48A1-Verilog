module DSP48A1 #(
    parameter A0REG = 0, // pipeline en. register or no register (0 or 1) 1st stage
    parameter A1REG = 1, // pipeline en. register or no register (0 or 1) 2nd stage
    parameter B0REG = 0, // ^^^^^^^^^^^^^^^^
    parameter B1REG = 1, // ^^^^^^^^^^^^^^^^
    parameter CREG = 1,
    parameter DREG = 1,
    parameter MREG = 1,
    parameter PREG = 1,
    parameter CARRYINREG = 1,
    parameter CARRYOUTREG = 1,
    parameter OPMODEREG = 1,
    parameter CARRYINSEL = "OPMODE5",
    parameter B_INPUT = "DIRECT", 
    parameter RSTTYPE = "SYNC"
)(
// INPUTS --------------------------------
    input [ 17 : 0 ] A, B, D,
    input [ 47 : 0 ] C,
    input CARRYIN,
    input CLK,
    input [ 7 : 0 ] OPMODE,
    input CEA, CEB, CEC, CECARRYIN, CED, CEM, CEOPMODE, CEP, // clk enable in ports
    input RSTA, RSTB, RSTC, RSTCARRYIN, RSTD, RSTM, RSTOPMODE, RSTP, // rst signals
    input [ 17 : 0 ] BCIN,
    input [ 47 : 0 ] PCIN,
// OUTPUTS -------------------------------
    output [ 17 : 0 ] BCOUT,
    output [ 47 : 0 ] PCOUT, P,
    output [ 35 : 0 ] M,
    output CARRYOUT, CARRYOUTF
);
wire [7 : 0] OPMODE_PL;
reg [ 17 : 0 ] B_stg0;
wire [ 17 : 0 ] A_stg1, B_stg1, D_stg1; 
wire [ 47 : 0 ] C_stg1;
wire [ 17 : 0 ] res_1;
reg [ 17 : 0 ] B_stg2;
//wire [ 17 : 0 ] B_stg3; = bcout
wire [ 17 : 0 ] A_stg2;
wire [ 35 : 0 ] product;
wire [ 35 : 0 ] M_bf;
wire [ 47 : 0 ] d_a_b_con;
reg [47 : 0] x_out;
reg [47 : 0] z_out;
wire cyi_out, CIN;
reg [47 : 0] p_reg;
reg CYO;



pipeline_sel #(OPMODEREG, 8, RSTTYPE) opmode_pl (CLK, RSTOPMODE, CEOPMODE, OPMODE, OPMODE_PL);

always @(*) begin
    if (B_INPUT == "DIRECT") begin
        B_stg0 = B;
    end
    else if (B_INPUT == "CASCADE") begin
        B_stg0 = BCIN;
    end
    else begin
        B_stg0 = {18{1'b0}};
    end
end

pipeline_sel #(A0REG, 18, RSTTYPE) pipeline_sel_A0 (CLK, RSTA, CEA, A, A_stg1);
pipeline_sel #(B0REG, 18, RSTTYPE) pipeline_sel_B0 (CLK, RSTB, CEB, B_stg0, B_stg1);
pipeline_sel #(CREG, 48, RSTTYPE) pipeline_sel_C (CLK, RSTC, CEC, C, C_stg1);
pipeline_sel #(DREG, 18, RSTTYPE) pipeline_sel_D (CLK, RSTD, CED, D, D_stg1);

addorsub add_sub (B_stg1, D_stg1, OPMODE_PL[6], res_1);

always @(*) begin
    if (!OPMODE_PL[4]) begin
        B_stg2 = B_stg1;
    end
    else begin
        B_stg2 = res_1;
    end
end

pipeline_sel #(B1REG, 18, RSTTYPE) pipeline_sel_B1 (CLK, RSTB, CEB, B_stg2, BCOUT);

pipeline_sel #(A1REG, 18, RSTTYPE) pipeline_sel_A1 (CLK, RSTA, CEA, A_stg1, A_stg2);

assign product = BCOUT * A_stg2;

pipeline_sel #(MREG, 36, RSTTYPE) pipeline_sel_M (CLK, RSTM, CEM, product, M_bf);
assign M = M_bf;

assign d_a_b_con = {D_stg1[11:0], A_stg2[17:0], BCOUT[17:0]};

always @(*) begin // mux x
    case (OPMODE_PL[1:0])
        2'b00: x_out = {48{1'b0}};
        2'b01: x_out = {12'b0, M_bf};
        2'b10: x_out = P;
        2'b11: x_out = d_a_b_con;
        default: x_out = {48{1'b0}};
    endcase
end

always @(*) begin // mux z
    case (OPMODE_PL[3:2])
        2'b00: z_out = {48{1'b0}};
        2'b01: z_out = PCIN;
        2'b10: z_out = P;
        2'b11: z_out = C_stg1;
        default: z_out = {48{1'b0}};
    endcase
end
pipeline_sel #(CARRYINREG, 1, RSTTYPE) pipeline_sel_CIN (CLK, RSTCARRYIN, CECARRYIN, CARRYIN, cyi_out);

generate
    if (CARRYINSEL == "OPMODE5") begin
        assign CIN = OPMODE_PL[5];
    end
    else if (CARRYINSEL == "CARRYIN") begin
        assign CIN = cyi_out; 
    end
    else begin : g_cin_zero
        assign CIN = 1'b0;
    end
endgenerate

always @(*) begin
    if (!OPMODE_PL[7]) begin
        {CYO, p_reg} = CIN + x_out + z_out;
    end
    else begin
        {CYO, p_reg} = z_out - (x_out + CIN);
    end
end

pipeline_sel #(CARRYOUTREG, 1, RSTTYPE) pipeline_cout (CLK, RSTCARRYIN, CECARRYIN, CYO, CARRYOUT);
assign CARRYOUTF = CARRYOUT;

pipeline_sel #(PREG, 48, RSTTYPE) pipeline_P (CLK, RSTP, CEP, p_reg, P);
assign PCOUT = P;

endmodule