`timescale 1ns / 1ps

module top_parking #(
    parameter DEBOUNCE_MAX = 1000000,
    parameter REFRESH_MAX = 100000
)(
    input clk,
    input btnL,
    input btnR,
    input btnC,
    output [7:0] an,
    output [6:0] sseg,
    output dp
);

    wire reset_n;
    wire a;
    wire b;
    wire car_enter;
    wire car_exit;
    wire [7:0] count;

    assign reset_n = ~btnC;

    debouncer #(
        .COUNT_MAX(DEBOUNCE_MAX)
    ) debounce_a (
        .clk(clk),
        .reset_n(reset_n),
        .btn(btnL),
        .clean(a)
    );

    debouncer #(
        .COUNT_MAX(DEBOUNCE_MAX)
    ) debounce_b (
        .clk(clk),
        .reset_n(reset_n),
        .btn(btnR),
        .clean(b)
    );

    parking_system system_inst (
        .clk(clk),
        .reset_n(reset_n),
        .a(a),
        .b(b),
        .car_enter(car_enter),
        .car_exit(car_exit),
        .count(count)
    );

    seven_segment #(
        .REFRESH_MAX(REFRESH_MAX)
    ) display_inst (
        .clk(clk),
        .reset_n(reset_n),
        .count(count),
        .an(an),
        .sseg(sseg),
        .dp(dp)
    );

endmodule