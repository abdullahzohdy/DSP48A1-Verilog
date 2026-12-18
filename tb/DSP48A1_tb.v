`timescale 1ns/1ps
module DSP48A1_tb ();

parameter A0REG = 0;
parameter A1REG = 1;
parameter B0REG = 0;
parameter B1REG = 1;
parameter CREG = 1;
parameter DREG = 1;
parameter MREG = 1;
parameter PREG = 1;
parameter CARRYINREG = 1;
parameter CARRYOUTREG = 1;
parameter OPMODEREG = 1;
parameter CARRYINSEL = "OPMODE5";
parameter B_INPUT = "DIRECT";
parameter RSTTYPE = "SYNC";
// Inputs ---------------------------
reg [17:0] A, B, D;
reg [47:0] C;
reg CARRYIN;
reg CLK;
reg [7:0] OPMODE;
reg CEA, CEB, CEC, CECARRYIN, CED, CEM, CEOPMODE, CEP;
reg RSTA, RSTB, RSTC, RSTCARRYIN, RSTD, RSTM, RSTOPMODE, RSTP;
reg [17:0] BCIN;
reg [47:0] PCIN;
// Outputs ---------------------------
wire [17:0] BCOUT;
wire [47:0] PCOUT, P;
wire [35:0] M;
wire CARRYOUT, CARRYOUTF;
//expected outputs for test 2.4
reg [47:0] P_expected;
reg CARRYOUT_expected;
// Instantiation of design 
DSP48A1 #(
        .A0REG(A0REG),
        .A1REG(A1REG),
        .B0REG(B0REG),
        .B1REG(B1REG),
        .CREG(CREG),
        .DREG(DREG),
        .MREG(MREG),
        .PREG(PREG),
        .CARRYINREG(CARRYINREG),
        .CARRYOUTREG(CARRYOUTREG),
        .OPMODEREG(OPMODEREG),
        .CARRYINSEL(CARRYINSEL),
        .B_INPUT(B_INPUT),
        .RSTTYPE(RSTTYPE)
) dut (
        .A(A), .B(B), .D(D),
        .C(C),
        .CARRYIN(CARRYIN),
        .CLK(CLK),
        .OPMODE(OPMODE),
        .CEA(CEA), .CEB(CEB), .CEC(CEC), .CECARRYIN(CECARRYIN),
        .CED(CED), .CEM(CEM), .CEOPMODE(CEOPMODE), .CEP(CEP),
        .RSTA(RSTA), .RSTB(RSTB), .RSTC(RSTC), .RSTCARRYIN(RSTCARRYIN),
        .RSTD(RSTD), .RSTM(RSTM), .RSTOPMODE(RSTOPMODE), .RSTP(RSTP),
        .BCIN(BCIN),
        .PCIN(PCIN),
        .BCOUT(BCOUT),
        .PCOUT(PCOUT), .P(P),
        .M(M),
        .CARRYOUT(CARRYOUT), .CARRYOUTF(CARRYOUTF)
    );
    integer i;
// clk gen
    initial begin
        CLK = 0;
        forever begin
            #5 CLK = ~CLK;
        end
    end
// Test 2.1: Verify Reset Operation 
    initial begin
        RSTA = 1; RSTB = 1; RSTC = 1; 
        RSTCARRYIN = 1; RSTD = 1; RSTM = 1; 
        RSTOPMODE = 1; RSTP = 1;
        for (i = 0; i < 5000 ; i = i + 1) begin
            A = $random;
            B = $random;
            D = $random;
            C = {$random, $random}; // as $random generates a max of 32-bit values, while C is a 48-bit input
            CARRYIN = {$random}%2; // generates 0 or 1 randomly
            OPMODE = $random;
            CEA = {$random}%2 ;
            CEB = {$random}%2 ; 
            CEC = {$random}%2 ; 
            CECARRYIN = {$random}%2 ;
            CED = {$random}%2 ; 
            CEM = {$random}%2 ; 
            CEOPMODE = {$random}%2 ;
            CEP = {$random}%2 ;
            BCIN = $random;
            PCIN = {$random, $random};
            #1;
            @(negedge CLK);
            if ((BCOUT != 0) || (PCOUT != 0) || (P != 0) || (M != 0) || (CARRYOUT != 0) || (CARRYOUTF != 0)) begin 
                $display (" Error in Test 2.1 : reset issue");
                $stop;
            end
        end
        $display ("Check for test 2.1 complete successfully");
        #1;
        //$stop;
    
// Test 2.2: Verify DSP Path 1
        @(negedge CLK);
        RSTA = 0; RSTB = 0; RSTC = 0; 
        RSTCARRYIN = 0; RSTD = 0; RSTM = 0; 
        RSTOPMODE = 0; RSTP = 0;
        CEA = 1; CEB = 1; CEC = 1; CECARRYIN = 1;
        CED = 1; CEM = 1; CEOPMODE = 1; CEP = 1;
        OPMODE =  8'b11011101;
        A = 20;
        B = 10; 
        C = 350; 
        D = 25;
        BCIN = $random;
        PCIN = {$random, $random};
        CARRYIN = {$random}%2;
        #1;
        repeat (4) @(negedge CLK);
        if ((BCOUT != 'hF) || (M != 'h12C) || (P != 'h32) || (PCOUT != 'h32) || (CARRYOUT != 0) || (CARRYOUTF != 0)) begin
            $display (" Error in Test 2.2 : issue in Path 1");
            $display("Actual -> BCOUT: %h, M: %h, P: %h, PCOUT: %h, CARRYOUT: %b, CARRYOUTF: %b", 
             BCOUT, M, P, PCOUT, CARRYOUT, CARRYOUTF);
            $display("Expected -> BCOUT: f, M: 12c, P: 32, PCOUT: 32, CARRYOUT: 0, CARRYOUTF: 0");
            $stop;
        end
        $display ("Check for test 2.2 complete successfully");
        #1;
        //$stop;

//Test 2.3: Verify DSP Path 2
        @(negedge CLK);
        OPMODE = 8'b00010000;
        A = 20; 
        B = 10; 
        C = 350;
        D = 25;
        BCIN = $random;
        PCIN = {$random, $random};
        CARRYIN = {$random}%2;
        #1;
        repeat (3) @(negedge CLK);
        if ((BCOUT != 'h23) || (M != 'h2BC) || (P != 0) || (PCOUT != 0) || (CARRYOUT != 0) || (CARRYOUTF != 0)) begin
            $display (" Error in Test 2.2 : issue in Path 2");
            $display("Actual -> BCOUT: %h, M: %h, P: %h, PCOUT: %h, CARRYOUT: %b, CARRYOUTF: %b", 
             BCOUT, M, P, PCOUT, CARRYOUT, CARRYOUTF);
            $display("Expected -> BCOUT: 23, M: 2bc, P: 0, PCOUT: 0, CARRYOUT: 0, CARRYOUTF: 0");
            $stop;
        end
        $display ("Check for test 2.3 complete successfully");
        #1;
        //$stop;

//Test 2.4: Verify DSP Path 3
        //reg [47:0] P_expected;
        //reg CARRYOUT_expected;

        @(negedge CLK); 

        P_expected = P;
        CARRYOUT_expected = CARRYOUT;

        OPMODE = 8'b00001010;
        A = 20; 
        B = 10; 
        C = 350;
        D = 25;
        BCIN = $random;
        PCIN = {$random, $random};
        CARRYIN = {$random}%2;

        #1;
        repeat (3) @(negedge CLK);
        // P and carryout should keep their value through the 3 clk edges (which is assigned to expected outputs)
        if ((BCOUT != 'hA) || (M != 'hC8) || (P != P_expected) || (CARRYOUT != CARRYOUTF)) begin
            $display (" Error in Test 2.2 : issue in Path 3");
            $display("Actual -> BCOUT: %h, M: %h, P: %h, PCOUT: %h, CARRYOUT: %b, CARRYOUTF: %b", 
             BCOUT, M, P, PCOUT, CARRYOUT, CARRYOUTF);
            $display("Expected -> BCOUT: A, M: C8, P: %h, PCOUT: %h, CARRYOUT: %h, CARRYOUTF: %h", P_expected, P_expected, CARRYOUT_expected, CARRYOUT_expected);
            $stop;
        end
        $display ("Check for test 2.4 complete successfully");
        #1;
        //$stop;

    //Test 2.5: Verify DSP Path 4
        @(negedge CLK);
        OPMODE = 8'b10100111;
        A = 5; 
        B = 6; 
        C = 350; 
        D = 25; 
        PCIN = 3000; 
        BCIN = $random;
        CARRYIN = {$random}%2;
        #1;
        repeat (3) @(negedge CLK);
        if ((BCOUT != 'h6) || (M != 'h1E) || (P != 'hFE6FFFEC0BB1) || (PCOUT != 'hFE6FFFEC0BB1) || (CARRYOUT != 1) || (CARRYOUTF != 1)) begin
            $display (" Error in Test 2.5 : issue in Path 4");
            $display("Actual -> BCOUT: %h, M: %h, P: %h, PCOUT: %h, CARRYOUT: %b, CARRYOUTF: %b", 
             BCOUT, M, P, PCOUT, CARRYOUT, CARRYOUTF);
            $display("Expected -> BCOUT: 6, M: 1e, P: FE6FFFEC0BB1, PCOUT: FE6FFFEC0BB1, CARRYOUT: 1, CARRYOUTF: 1");
            $stop;
        end
        $display ("Check for test 2.5 complete successfully");
        #1;

    end
endmodule