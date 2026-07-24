module activation (
    input wire signed [31:0] data_in,
    output wire signed [7:0] data_out
);
    // Simple approximation of Tanh for Q0.7 fixed point (scaled by 128)
    // Products of two Q0.7 numbers are Q0.14 (scaled by 2^14).
    // To restore it to 8-bit Q0.7, we shift right by 7.
    wire signed [31:0] shifted = data_in >>> 7;
    
    // Tanh non-linearity approximation: clip values between -128 and 127
    assign data_out = (shifted > 127) ? 8'd127 :
                      (shifted < -128) ? -8'd128 :
                      shifted[7:0];
endmodule
