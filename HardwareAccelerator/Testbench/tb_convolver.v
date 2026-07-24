`timescale 1ns / 1ps

module tb_convolver;
    reg clk;
    reg reset;
    reg load_weights;
    
    reg signed [7:0] w [0:24];
    reg signed [7:0] p [0:24];
    wire signed [31:0] conv_out;

    convolver uut (
        .clk(clk), .reset(reset), .load_weights(load_weights),
        .w0(w[0]), .w1(w[1]), .w2(w[2]), .w3(w[3]), .w4(w[4]),
        .w5(w[5]), .w6(w[6]), .w7(w[7]), .w8(w[8]), .w9(w[9]),
        .w10(w[10]), .w11(w[11]), .w12(w[12]), .w13(w[13]), .w14(w[14]),
        .w15(w[15]), .w16(w[16]), .w17(w[17]), .w18(w[18]), .w19(w[19]),
        .w20(w[20]), .w21(w[21]), .w22(w[22]), .w23(w[23]), .w24(w[24]),
        
        .p0(p[0]), .p1(p[1]), .p2(p[2]), .p3(p[3]), .p4(p[4]),
        .p5(p[5]), .p6(p[6]), .p7(p[7]), .p8(p[8]), .p9(p[9]),
        .p10(p[10]), .p11(p[11]), .p12(p[12]), .p13(p[13]), .p14(p[14]),
        .p15(p[15]), .p16(p[16]), .p17(p[17]), .p18(p[18]), .p19(p[19]),
        .p20(p[20]), .p21(p[21]), .p22(p[22]), .p23(p[23]), .p24(p[24]),
        .conv_out(conv_out)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    integer i;
    initial begin
        $dumpfile("convolver_waves.vcd");
        $dumpvars(0, tb_convolver);
        
        reset = 1;
        load_weights = 0;
        for(i=0; i<25; i=i+1) begin
            w[i] = i; // simple increasing weights
            p[i] = 1; // simple pixels
        end
        #20 reset = 0; load_weights = 1;
        #10 load_weights = 0;
        
        // Wait for addition tree to propagate (6 clock cycles = 60ns, so wait 100ns to be safe)
        #100;
        $display("Convolver Output: %d", conv_out);
        if (conv_out == 300) $display("SIMULATION PASSED");
        else $display("SIMULATION FAILED");
        $finish;
    end
endmodule
