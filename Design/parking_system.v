`timescale 1ns / 1ps

module parking_system(
    input clk,
    input reset_n,
    input a,
    input b,
    output car_enter,
    output car_exit,
    output [7:0] count
);

    parking_fsm fsm_inst (
        .clk(clk),
        .reset_n(reset_n),
        .a(a),
        .b(b),
        .car_enter(car_enter),
        .car_exit(car_exit)
    );

    occupancy_counter counter_inst (
        .clk(clk),
        .reset_n(reset_n),
        .car_enter(car_enter),
        .car_exit(car_exit),
        .count(count)
    );

endmodule