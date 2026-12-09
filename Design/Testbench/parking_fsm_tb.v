`timescale 1ns / 1ps

module parking_fsm_tb;

    reg clk = 0;
    reg reset_n = 0;
    reg a = 0;
    reg b = 0;

    wire car_enter;
    wire car_exit;

    integer errors = 0;
    integer tests = 0;

    parking_fsm uut (
        .clk(clk),
        .reset_n(reset_n),
        .a(a),
        .b(b),
        .car_enter(car_enter),
        .car_exit(car_exit)
    );

    always #5 clk = ~clk;

    task check;
        input [1:0] sensors;
        input expected_enter;
        input expected_exit;

        begin
            @(negedge clk);

            {a, b} = sensors;

            @(posedge clk);
            #1;

            tests = tests + 1;

            if (car_enter !== expected_enter ||
                car_exit !== expected_exit) begin

                errors = errors + 1;

                $display("FAIL: ab=%b enter=%b exit=%b expected=%b%b",
                    sensors, car_enter, car_exit,
                    expected_enter, expected_exit);
            end
            else begin
                $display("PASS: ab=%b enter=%b exit=%b",
                    sensors, car_enter, car_exit);
            end
        end
    endtask

    initial begin

        #20;
        reset_n = 1;

        // Test 1: Car entering
        $display("--- CAR ENTERING ---");

        check(2'b00, 0, 0);
        check(2'b10, 0, 0);
        check(2'b11, 0, 0);
        check(2'b01, 0, 0);
        check(2'b00, 1, 0);
        check(2'b00, 0, 0);

        // Test 2: Car exiting
        $display("--- CAR EXITING ---");

        check(2'b01, 0, 0);
        check(2'b11, 0, 0);
        check(2'b10, 0, 0);
        check(2'b00, 0, 1);
        check(2'b00, 0, 0);

        // Test 3: Pedestrian at sensor A
        $display("--- PEDESTRIAN A ---");

        check(2'b10, 0, 0);
        check(2'b00, 0, 0);

        // Test 4: Pedestrian at sensor B
        $display("--- PEDESTRIAN B ---");

        check(2'b01, 0, 0);
        check(2'b00, 0, 0);

        // Test 5: Slow-moving car
        $display("--- SLOW CAR ---");

        check(2'b10, 0, 0);
        check(2'b10, 0, 0);
        check(2'b11, 0, 0);
        check(2'b11, 0, 0);
        check(2'b01, 0, 0);
        check(2'b01, 0, 0);
        check(2'b00, 1, 0);
        check(2'b00, 0, 0);

        // Test 6: Invalid sequence
        $display("--- INVALID SEQUENCE ---");

        check(2'b11, 0, 0);
        check(2'b10, 0, 0);
        check(2'b00, 0, 0);

        // Test 7: Incomplete entry
        $display("--- INCOMPLETE ENTRY ---");

        check(2'b10, 0, 0);
        check(2'b11, 0, 0);
        check(2'b00, 0, 0);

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