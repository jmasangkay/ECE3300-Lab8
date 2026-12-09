`timescale 1ns / 1ps

module debouncer #(
    parameter COUNT_MAX = 1000000
)(
    input clk,
    input reset_n,
    input btn,
    output reg clean
);

    reg sync1;
    reg sync2;
    reg [31:0] counter;

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            sync1 <= 0;
            sync2 <= 0;
        end
        else begin
            sync1 <= btn;
            sync2 <= sync1;
        end
    end

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            counter <= 0;
            clean <= 0;
        end
        else begin
            if (sync2 == clean)
                counter <= 0;

            else if (counter == COUNT_MAX - 1) begin
                clean <= sync2;
                counter <= 0;
            end

            else
                counter <= counter + 1'b1;
        end
    end

endmodule