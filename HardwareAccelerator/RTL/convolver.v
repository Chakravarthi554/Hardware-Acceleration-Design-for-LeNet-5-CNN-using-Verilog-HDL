module convolver (
    input wire clk,
    input wire reset,
    input wire load_weights,
    input wire signed [7:0] w0, w1, w2, w3, w4, w5, w6, w7, w8, w9,
    input wire signed [7:0] w10, w11, w12, w13, w14, w15, w16, w17, w18, w19,
    input wire signed [7:0] w20, w21, w22, w23, w24,
    input wire signed [7:0] p0, p1, p2, p3, p4, p5, p6, p7, p8, p9,
    input wire signed [7:0] p10, p11, p12, p13, p14, p15, p16, p17, p18, p19,
    input wire signed [7:0] p20, p21, p22, p23, p24,
    output wire signed [31:0] conv_out
);
    wire signed [15:0] prod [0:24];

    // Instantiate 25 Store Multipliers
    store_multiplier sm0 (.clk(clk), .reset(reset), .weight_in(w0), .load_weight(load_weights), .pixel_in(p0), .product_out(prod[0]));
    store_multiplier sm1 (.clk(clk), .reset(reset), .weight_in(w1), .load_weight(load_weights), .pixel_in(p1), .product_out(prod[1]));
    store_multiplier sm2 (.clk(clk), .reset(reset), .weight_in(w2), .load_weight(load_weights), .pixel_in(p2), .product_out(prod[2]));
    store_multiplier sm3 (.clk(clk), .reset(reset), .weight_in(w3), .load_weight(load_weights), .pixel_in(p3), .product_out(prod[3]));
    store_multiplier sm4 (.clk(clk), .reset(reset), .weight_in(w4), .load_weight(load_weights), .pixel_in(p4), .product_out(prod[4]));
    
    store_multiplier sm5 (.clk(clk), .reset(reset), .weight_in(w5), .load_weight(load_weights), .pixel_in(p5), .product_out(prod[5]));
    store_multiplier sm6 (.clk(clk), .reset(reset), .weight_in(w6), .load_weight(load_weights), .pixel_in(p6), .product_out(prod[6]));
    store_multiplier sm7 (.clk(clk), .reset(reset), .weight_in(w7), .load_weight(load_weights), .pixel_in(p7), .product_out(prod[7]));
    store_multiplier sm8 (.clk(clk), .reset(reset), .weight_in(w8), .load_weight(load_weights), .pixel_in(p8), .product_out(prod[8]));
    store_multiplier sm9 (.clk(clk), .reset(reset), .weight_in(w9), .load_weight(load_weights), .pixel_in(p9), .product_out(prod[9]));
    
    store_multiplier sm10 (.clk(clk), .reset(reset), .weight_in(w10), .load_weight(load_weights), .pixel_in(p10), .product_out(prod[10]));
    store_multiplier sm11 (.clk(clk), .reset(reset), .weight_in(w11), .load_weight(load_weights), .pixel_in(p11), .product_out(prod[11]));
    store_multiplier sm12 (.clk(clk), .reset(reset), .weight_in(w12), .load_weight(load_weights), .pixel_in(p12), .product_out(prod[12]));
    store_multiplier sm13 (.clk(clk), .reset(reset), .weight_in(w13), .load_weight(load_weights), .pixel_in(p13), .product_out(prod[13]));
    store_multiplier sm14 (.clk(clk), .reset(reset), .weight_in(w14), .load_weight(load_weights), .pixel_in(p14), .product_out(prod[14]));
    
    store_multiplier sm15 (.clk(clk), .reset(reset), .weight_in(w15), .load_weight(load_weights), .pixel_in(p15), .product_out(prod[15]));
    store_multiplier sm16 (.clk(clk), .reset(reset), .weight_in(w16), .load_weight(load_weights), .pixel_in(p16), .product_out(prod[16]));
    store_multiplier sm17 (.clk(clk), .reset(reset), .weight_in(w17), .load_weight(load_weights), .pixel_in(p17), .product_out(prod[17]));
    store_multiplier sm18 (.clk(clk), .reset(reset), .weight_in(w18), .load_weight(load_weights), .pixel_in(p18), .product_out(prod[18]));
    store_multiplier sm19 (.clk(clk), .reset(reset), .weight_in(w19), .load_weight(load_weights), .pixel_in(p19), .product_out(prod[19]));
    
    store_multiplier sm20 (.clk(clk), .reset(reset), .weight_in(w20), .load_weight(load_weights), .pixel_in(p20), .product_out(prod[20]));
    store_multiplier sm21 (.clk(clk), .reset(reset), .weight_in(w21), .load_weight(load_weights), .pixel_in(p21), .product_out(prod[21]));
    store_multiplier sm22 (.clk(clk), .reset(reset), .weight_in(w22), .load_weight(load_weights), .pixel_in(p22), .product_out(prod[22]));
    store_multiplier sm23 (.clk(clk), .reset(reset), .weight_in(w23), .load_weight(load_weights), .pixel_in(p23), .product_out(prod[23]));
    store_multiplier sm24 (.clk(clk), .reset(reset), .weight_in(w24), .load_weight(load_weights), .pixel_in(p24), .product_out(prod[24]));

    // Instantiate Addition Tree
    addition_tree adder_tree (
        .clk(clk),
        .reset(reset),
        .in0(prod[0]), .in1(prod[1]), .in2(prod[2]), .in3(prod[3]), .in4(prod[4]),
        .in5(prod[5]), .in6(prod[6]), .in7(prod[7]), .in8(prod[8]), .in9(prod[9]),
        .in10(prod[10]), .in11(prod[11]), .in12(prod[12]), .in13(prod[13]), .in14(prod[14]),
        .in15(prod[15]), .in16(prod[16]), .in17(prod[17]), .in18(prod[18]), .in19(prod[19]),
        .in20(prod[20]), .in21(prod[21]), .in22(prod[22]), .in23(prod[23]), .in24(prod[24]),
        .sum_out(conv_out)
    );

endmodule
