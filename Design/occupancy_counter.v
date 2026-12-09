`timescale 1ns / 1ps

module occupancy_counter(
    input clk,
    input reset_n,
    input car_enter,
    input car_exit,
    output reg [7:0] count
);

    always @(posedge clk or negedge reset_n) begin

        if (!reset_n)
            count <= 8'd0;

        else begin

            case ({car_enter, car_exit})

                2'b10: begin
                    if (count < 8'd255)
                        count <= count + 1'b1;
                end

                2'b01: begin
                    if (count > 8'd0)
                        count <= count - 1'b1;
                end

                default: count <= count;

            endcase

        end

    end

endmodule