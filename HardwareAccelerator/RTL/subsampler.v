module subsampler (
    input wire clk,
    input wire reset,
    input wire valid_in,
    input wire signed [7:0] p1, p2, p3, p4,
    output reg signed [7:0] pool_out,
    output reg valid_out
);
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            pool_out <= 0;
            valid_out <= 0;
        end else begin
            valid_out <= valid_in;
            if (valid_in) begin
                // Sum and divide by 4 (shift right by 2) for Average Pooling
                pool_out <= (p1 + p2 + p3 + p4) >>> 2;
            end
        end
    end
endmodule
