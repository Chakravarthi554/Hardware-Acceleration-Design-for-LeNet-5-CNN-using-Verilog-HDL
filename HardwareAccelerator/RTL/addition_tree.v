module addition_tree (
    input wire clk,
    input wire reset,
    input wire signed [15:0] in0, in1, in2, in3, in4, in5, in6, in7, in8, in9,
    input wire signed [15:0] in10, in11, in12, in13, in14, in15, in16, in17, in18, in19,
    input wire signed [15:0] in20, in21, in22, in23, in24,
    output reg signed [31:0] sum_out
);
    // Simple pipelined addition tree
    reg signed [31:0] sum_stage1 [0:12];
    reg signed [31:0] sum_stage2 [0:6];
    reg signed [31:0] sum_stage3 [0:3];
    reg signed [31:0] sum_stage4 [0:1];
    
    integer i;
    
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            sum_out <= 0;
            for(i=0; i<13; i=i+1) sum_stage1[i] <= 0;
            for(i=0; i<7; i=i+1) sum_stage2[i] <= 0;
            for(i=0; i<4; i=i+1) sum_stage3[i] <= 0;
            sum_stage4[0] <= 0;
            sum_stage4[1] <= 0;
        end else begin
            sum_stage1[0] <= in0 + in1;
            sum_stage1[1] <= in2 + in3;
            sum_stage1[2] <= in4 + in5;
            sum_stage1[3] <= in6 + in7;
            sum_stage1[4] <= in8 + in9;
            sum_stage1[5] <= in10 + in11;
            sum_stage1[6] <= in12 + in13;
            sum_stage1[7] <= in14 + in15;
            sum_stage1[8] <= in16 + in17;
            sum_stage1[9] <= in18 + in19;
            sum_stage1[10] <= in20 + in21;
            sum_stage1[11] <= in22 + in23;
            sum_stage1[12] <= in24;
            
            sum_stage2[0] <= sum_stage1[0] + sum_stage1[1];
            sum_stage2[1] <= sum_stage1[2] + sum_stage1[3];
            sum_stage2[2] <= sum_stage1[4] + sum_stage1[5];
            sum_stage2[3] <= sum_stage1[6] + sum_stage1[7];
            sum_stage2[4] <= sum_stage1[8] + sum_stage1[9];
            sum_stage2[5] <= sum_stage1[10] + sum_stage1[11];
            sum_stage2[6] <= sum_stage1[12];
            
            sum_stage3[0] <= sum_stage2[0] + sum_stage2[1];
            sum_stage3[1] <= sum_stage2[2] + sum_stage2[3];
            sum_stage3[2] <= sum_stage2[4] + sum_stage2[5];
            sum_stage3[3] <= sum_stage2[6];
            
            sum_stage4[0] <= sum_stage3[0] + sum_stage3[1];
            sum_stage4[1] <= sum_stage3[2] + sum_stage3[3];
            
            sum_out <= sum_stage4[0] + sum_stage4[1];
        end
    end
endmodule
