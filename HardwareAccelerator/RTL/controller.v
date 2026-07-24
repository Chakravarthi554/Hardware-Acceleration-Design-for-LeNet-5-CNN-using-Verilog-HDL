module controller (
    input wire clk,
    input wire reset,
    input wire start,
    output reg load_weights,
    output reg conv_enable,
    output reg pool_enable,
    output reg done
);
    reg [2:0] state;
    localparam IDLE = 0, LOAD = 1, COMPUTE = 2, POOL = 3, DONE = 4;
    reg [7:0] counter;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= IDLE;
            load_weights <= 0;
            conv_enable <= 0;
            pool_enable <= 0;
            done <= 0;
            counter <= 0;
        end else begin
            case (state)
                IDLE: begin
                    if (start) state <= LOAD;
                    done <= 0;
                end
                LOAD: begin
                    load_weights <= 1;
                    state <= COMPUTE;
                end
                COMPUTE: begin
                    load_weights <= 0;
                    conv_enable <= 1;
                    counter <= counter + 1;
                    if (counter == 100) begin
                        state <= POOL;
                        conv_enable <= 0;
                        counter <= 0;
                    end
                end
                POOL: begin
                    pool_enable <= 1;
                    counter <= counter + 1;
                    if (counter == 25) begin
                        state <= DONE;
                        pool_enable <= 0;
                    end
                end
                DONE: begin
                    done <= 1;
                    state <= IDLE;
                end
            endcase
        end
    end
endmodule
