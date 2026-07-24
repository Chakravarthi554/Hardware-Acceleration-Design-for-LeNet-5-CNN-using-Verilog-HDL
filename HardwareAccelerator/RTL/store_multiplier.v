module store_multiplier (
    input wire clk,
    input wire reset,
    input wire signed [7:0] weight_in,
    input wire load_weight,
    input wire signed [7:0] pixel_in,
    output reg signed [15:0] product_out
);
    reg signed [7:0] weight_reg;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            weight_reg <= 0;
            product_out <= 0;
        end else begin
            if (load_weight) begin
                weight_reg <= weight_in;
            end
            product_out <= pixel_in * weight_reg;
        end
    end
endmodule
