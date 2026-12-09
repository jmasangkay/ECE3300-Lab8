`timescale 1ns / 1ps

module seven_segment #(
    parameter REFRESH_MAX = 100000
)(
    input clk,
    input reset_n,
    input [7:0] count,
    output reg [7:0] an,
    output reg [6:0] sseg,
    output dp
);

    reg [31:0] refresh_counter;
    reg [1:0] digit_select;
    reg [3:0] digit;

    wire [3:0] ones;
    wire [3:0] tens;
    wire [3:0] hundreds;

    assign ones = count % 10;
    assign tens = (count / 10) % 10;
    assign hundreds = count / 100;

    assign dp = 1'b1;

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            refresh_counter <= 0;
            digit_select <= 0;
        end
        else begin
            if (refresh_counter == REFRESH_MAX - 1) begin
                refresh_counter <= 0;

                if (digit_select == 2)
                    digit_select <= 0;
                else
                    digit_select <= digit_select + 1'b1;
            end
            else
                refresh_counter <= refresh_counter + 1'b1;
        end
    end

    always @(*) begin

        case (digit_select)

            2'd0: begin
                an = 8'b11111110;
                digit = ones;
            end

            2'd1: begin
                an = 8'b11111101;
                digit = tens;
            end

            2'd2: begin
                an = 8'b11111011;
                digit = hundreds;
            end

            default: begin
                an = 8'b11111111;
                digit = 0;
            end

        endcase

        case (digit)
            4'd0: sseg = 7'b1000000;
            4'd1: sseg = 7'b1111001;
            4'd2: sseg = 7'b0100100;
            4'd3: sseg = 7'b0110000;
            4'd4: sseg = 7'b0011001;
            4'd5: sseg = 7'b0010010;
            4'd6: sseg = 7'b0000010;
            4'd7: sseg = 7'b1111000;
            4'd8: sseg = 7'b0000000;
            4'd9: sseg = 7'b0010000;
            default: sseg = 7'b1111111;
        endcase

    end

endmodule