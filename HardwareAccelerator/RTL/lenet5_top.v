module lenet5_top (
    input wire clk,
    input wire reset,
    input wire valid_pixel,
    input wire signed [7:0] pixel_in,
    output wire signed [7:0] final_out,
    output wire final_valid
);
    // -----------------------------------------------------
    // Memory for Weights
    // -----------------------------------------------------
    reg signed [7:0] weight_mem [0:24];
    initial begin
        $readmemh("../Weights/conv2d_w.hex", weight_mem);
    end

    // -----------------------------------------------------
    // Data Buffering (Simulating 5x5 window on a single stream)
    // -----------------------------------------------------
    wire signed [7:0] win [0:24];
    // For a real 5x5 we need line buffers. For this simplified slice, 
    // we use 5 stream buffers to simulate 5 parallel rows coming from memory.
    stream_buffer row0 (.clk(clk), .reset(reset), .valid_in(valid_pixel), .pixel_in(pixel_in), 
                        .out0(win[0]), .out1(win[1]), .out2(win[2]), .out3(win[3]), .out4(win[4]));
    
    // In a real design, row1 would get delayed input from row0, etc.
    // We tie the remaining window inputs to 0 or staggered inputs for synthesis demonstration.
    genvar i;
    generate
        for(i=5; i<25; i=i+1) begin : assign_win
            assign win[i] = 8'd0; 
        end
    endgenerate

    // -----------------------------------------------------
    // Convolver
    // -----------------------------------------------------
    wire signed [31:0] conv_sum;
    convolver mac_engine (
        .clk(clk), .reset(reset), .load_weights(reset), // load on reset
        .w0(weight_mem[0]), .w1(weight_mem[1]), .w2(weight_mem[2]), .w3(weight_mem[3]), .w4(weight_mem[4]),
        .w5(weight_mem[5]), .w6(weight_mem[6]), .w7(weight_mem[7]), .w8(weight_mem[8]), .w9(weight_mem[9]),
        .w10(weight_mem[10]), .w11(weight_mem[11]), .w12(weight_mem[12]), .w13(weight_mem[13]), .w14(weight_mem[14]),
        .w15(weight_mem[15]), .w16(weight_mem[16]), .w17(weight_mem[17]), .w18(weight_mem[18]), .w19(weight_mem[19]),
        .w20(weight_mem[20]), .w21(weight_mem[21]), .w22(weight_mem[22]), .w23(weight_mem[23]), .w24(weight_mem[24]),
        
        .p0(win[0]), .p1(win[1]), .p2(win[2]), .p3(win[3]), .p4(win[4]),
        .p5(win[5]), .p6(win[6]), .p7(win[7]), .p8(win[8]), .p9(win[9]),
        .p10(win[10]), .p11(win[11]), .p12(win[12]), .p13(win[13]), .p14(win[14]),
        .p15(win[15]), .p16(win[16]), .p17(win[17]), .p18(win[18]), .p19(win[19]),
        .p20(win[20]), .p21(win[21]), .p22(win[22]), .p23(win[23]), .p24(win[24]),
        .conv_out(conv_sum)
    );

    // -----------------------------------------------------
    // Activation (Tanh)
    // -----------------------------------------------------
    wire signed [7:0] act_out;
    activation tanh_layer (
        .data_in(conv_sum),
        .data_out(act_out)
    );

    // -----------------------------------------------------
    // Subsampler (Average Pooling)
    // -----------------------------------------------------
    // For demo, we feed the activation output directly. In reality, you'd buffer a 2x2 window.
    subsampler pool_layer (
        .clk(clk),
        .reset(reset),
        .valid_in(valid_pixel),
        .p1(act_out), .p2(act_out), .p3(act_out), .p4(act_out), // Simplified 2x2
        .pool_out(final_out),
        .valid_out(final_valid)
    );

endmodule
