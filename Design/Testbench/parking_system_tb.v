`timescale 1ns / 1ps

module parking_system_tb;

    reg clk = 0;
    reg reset_n = 0;
    reg a = 0;
    reg b = 0;

    wire car_enter;
    wire car_exit;
    wire [7:0] count;

    integer errors = 0;
    integer tests = 0;

    parking_system uut (
        .clk(clk),
        .reset_n(reset_n),
        .a(a),
        .b(b),
        .car_enter(car_enter),
        .car_exit(car_exit),
        .count(count)
    );

    always #5 clk = ~clk;

    task check;
        input [1:0] sensors;
        input [7:0] expected;

        begin
            @(negedge clk);

            {a, b} = sensors;

            @(posedge clk);
            #1;

            tests = tests + 1;

            if (count !== expected) begin
                errors = errors + 1;

                $display("FAIL: ab=%b count=%d expected=%d",
                         sensors, count, expected);
            end
            else begin
                $display("PASS: ab=%b count=%d",
                         sensors, count);
            end
        end
    endtask

    initial begin

        #20;
        reset_n = 1;

        // First car enters
        $display("--- FIRST CAR ENTERS ---");

        check(2'b00, 0);
        check(2'b10, 0);
        check(2'b11, 0);
        check(2'b01, 0);
        check(2'b00, 0);
        check(2'b00, 1);

        // Second car enters
        $display("--- SECOND CAR ENTERS ---");

        check(2'b10, 1);
        check(2'b11, 1);
        check(2'b01, 1);
        check(2'b00, 1);
        check(2'b00, 2);

        // First car exits
        $display("--- FIRST CAR EXITS ---");

        check(2'b01, 2);
        check(2'b11, 2);
        check(2'b10, 2);
        check(2'b00, 2);
        check(2'b00, 1);

        // Pedestrian at sensor A
        $display("--- PEDESTRIAN A ---");

        check(2'b10, 1);
        check(2'b00, 1);

        // Pedestrian at sensor B
        $display("--- PEDESTRIAN B ---");

        check(2'b01, 1);
        check(2'b00, 1);

        // Invalid sequence
        $display("--- INVALID SEQUENCE ---");

        check(2'b11, 1);
        check(2'b10, 1);
        check(2'b00, 1);

        // Incomplete entry
        $display("--- INCOMPLETE ENTRY ---");

        check(2'b10, 1);
        check(2'b11, 1);
        check(2'b00, 1);

        // Second car exits
        $display("--- SECOND CAR EXITS ---");

        check(2'b01, 1);
        check(2'b11, 1);
        check(2'b10, 1);
        check(2'b00, 1);
        check(2'b00, 0);

        // Prevent negative count
        $display("--- PREVENT UNDERFLOW ---");

        check(2'b01, 0);
        check(2'b11, 0);
        check(2'b10, 0);
        check(2'b00, 0);
        check(2'b00, 0);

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