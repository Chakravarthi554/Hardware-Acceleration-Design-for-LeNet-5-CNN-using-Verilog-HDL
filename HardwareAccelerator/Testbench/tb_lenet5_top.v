`timescale 1ns / 1ps

module tb_lenet5_top;
    reg clk;
    reg reset;
    reg valid_pixel;
    reg signed [7:0] pixel_in;
    wire signed [7:0] final_out;
    wire final_valid;

    lenet5_top uut (
        .clk(clk),
        .reset(reset),
        .valid_pixel(valid_pixel),
        .pixel_in(pixel_in),
        .final_out(final_out),
        .final_valid(final_valid)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    integer i;
    initial begin
        $dumpfile("lenet5_top_waves.vcd");
        $dumpvars(0, tb_lenet5_top);
        
        reset = 1;
        valid_pixel = 0;
        pixel_in = 0;
        
        #20 reset = 0;
        
        // Stream in some pixels
        for(i=0; i<25; i=i+1) begin
            #10 valid_pixel = 1; pixel_in = 8'd2; // pixel intensity of 2
        end
        #10 valid_pixel = 0;
        
        // Wait for pipeline delays
        #100;
        
        $display("Final Subsampler Output: %d", final_out);
        $display("FULL SYSTEM SIMULATION COMPLETE");
        
        $finish;
    end
endmodule
