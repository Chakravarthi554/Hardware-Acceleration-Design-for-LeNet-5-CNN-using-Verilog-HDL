module stream_buffer (
    input wire clk,
    input wire reset,
    input wire valid_in,
    input wire signed [7:0] pixel_in,
    output reg signed [7:0] out0, out1, out2, out3, out4
);
    // Simple 5-tap shift register for one row of a 5x5 convolution window
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            out0 <= 0; out1 <= 0; out2 <= 0; out3 <= 0; out4 <= 0;
        end else if (valid_in) begin
            out4 <= out3;
            out3 <= out2;
            out2 <= out1;
            out1 <= out0;
            out0 <= pixel_in;
        end
    end
endmodule
