module seg7_hex_driver
(
    input clk,
    input rst,
    input [15:0] count,
    output reg [6:0] seg,
    output dp,
    output reg [3:0] an
);

    wire [6:0] seg0, seg1, seg2, seg3;

    // Split hex characters into separate seg7 digits
    hex_to_seg7 digit0(.clk(clk), .count(count[3:0]), .seg(seg0));
    hex_to_seg7 digit1(.clk(clk), .count(count[7:4]), .seg(seg1));
    hex_to_seg7 digit2(.clk(clk), .count(count[11:8]), .seg(seg2));
    hex_to_seg7 digit3(.clk(clk), .count(count[15:12]), .seg(seg3));


    // Set up anode switcher for 4 digits
    anode_switch_driver #(
        .SWITCHING_FREQ(60 * 4),
        .SYSTEM_FREQ(100000000)
    )
    anode_switcher(
        .clk(clk),
        .rst(rst),
        .seg0(seg0),
        .seg1(seg1),
        .seg2(seg2),
        .seg3(seg3),
        .an(an),
        .seg(seg)
    );

    // Clear decimal point. This module is for integers only
    assign dp = 1'b1;

endmodule

module hex_to_seg7
(
    input clk,
    input [3:0] count,
    output reg [6:0] seg
);

    always @(posedge clk) begin
        case (count) //case statement
            4'b0000: seg = 7'b1000000; //0
            4'b0001: seg = 7'b1111001; //1
            4'b0010: seg = 7'b0100100; //2
            4'b0011: seg = 7'b0110000; //3
            4'b0100: seg = 7'b0011001; //4
            4'b0101: seg = 7'b0010010; //5
            4'b0110: seg = 7'b0000010; //6
            4'b0111: seg = 7'b1111000; //7
            4'b1000: seg = 7'b0000000; //8
            4'b1001: seg = 7'b0011000; //9
            4'b1010: seg = 7'b0001000; //A
            4'b1011: seg = 7'b0000011; //B
            4'b1100: seg = 7'b1000110; //C
            4'b1101: seg = 7'b0100001; //D
            4'b1110: seg = 7'b0000110; //E
            4'b1111: seg = 7'b0001110; //F
            default seg = 7'b0111111; // invalid
        endcase
    end

endmodule

module anode_switch_driver #(
    parameter SWITCHING_FREQ = 1,
    parameter SYSTEM_FREQ = 100000000
)
(
    input clk,
    input rst,
    input [6:0] seg0, seg1, seg2, seg3,
    output reg [6:0] seg,
    output reg [3:0] an
);
    reg [31:0] an_switcher = 0;

    always @(posedge clk) begin
        if(rst) begin 
            an <= 4'b1110;
            seg <= 7'b0111111;
        end
        else begin
            if(an_switcher == (SYSTEM_FREQ / SWITCHING_FREQ)) begin
                an <= {an[2:0], an[3]};
                an_switcher <= 0;
            end
            else begin
                an_switcher <= an_switcher + 1;
            end

            case(an)
                4'b1110: seg <= seg0;
                4'b1101: seg <= seg1;
                4'b1011: seg <= seg2;
                4'b0111: seg <= seg3;
                default: seg <= 7'b0111111;
            endcase
        end
    end

endmodule