module slow_clk #(
    parameter FREQ = 1,
    parameter SYSTEM_FREQ = 100000000
)
(
    input clk,
    input rst,
    output reg slow_clk
);

    reg [31:0] counter;
    always @(posedge clk) begin
        if(rst) begin 
            counter <= 0;
        end
        else begin
            // Clock division logic
            if(counter == (SYSTEM_FREQ / (2*FREQ))) begin
                slow_clk <= ~slow_clk;
                counter <= 0;
            end
            else begin 
                counter <= counter + 1;
            end
        end
    end

endmodule