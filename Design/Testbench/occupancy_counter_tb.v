`timescale 1ns / 1ps

module occupancy_counter_tb;

    reg clk = 0;
    reg reset_n = 0;
    reg car_enter = 0;
    reg car_exit = 0;

    wire [7:0] count;

    integer errors = 0;
    integer tests = 0;
    integer i;

    occupancy_counter uut (
        .clk(clk),
        .reset_n(reset_n),
        .car_enter(car_enter),
        .car_exit(car_exit),
        .count(count)
    );

    always #5 clk = ~clk;

    task check;
        input enter_signal;
        input exit_signal;
        input [7:0] expected;

        begin
            @(negedge clk);

            car_enter = enter_signal;
            car_exit = exit_signal;

            @(posedge clk);
            #1;

            tests = tests + 1;

            if (count !== expected) begin
                errors = errors + 1;

                $display("FAIL: count=%d expected=%d",
                         count, expected);
            end
            else begin
                $display("PASS: count=%d", count);
            end
        end
    endtask

    initial begin

        #20;
        reset_n = 1;

        // Initial count
        check(0, 0, 0);

        // Prevent underflow
        check(0, 1, 0);

        // Two cars enter
        check(1, 0, 1);
        check(1, 0, 2);

        // Hold count
        check(0, 0, 2);

        // Simultaneous entry and exit
        check(1, 1, 2);

        // Two cars exit
        check(0, 1, 1);
        check(0, 1, 0);

        // Prevent negative count
        check(0, 1, 0);

        // Fill parking lot
        for (i = 1; i <= 255; i = i + 1)
            check(1, 0, i);

        // Prevent overflow
        check(1, 0, 255);

        // Car exits full parking lot
        check(0, 1, 254);

        // Reset counter
        @(negedge clk);
        reset_n = 0;

        #1;
        check(0, 0, 0);

        $display("==========================");
        $display("Total tests: %0d", tests);
        $display("Total errors: %0d", errors);

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TEST FAILED");

        $display("==========================");

        $finish;
    end

endmodule