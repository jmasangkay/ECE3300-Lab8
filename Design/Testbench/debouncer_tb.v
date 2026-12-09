`timescale 1ns / 1ps

module debouncer_tb;

    reg clk = 0;
    reg reset_n = 0;
    reg btn = 0;

    wire clean;

    integer errors = 0;
    integer tests = 0;

    debouncer #(
        .COUNT_MAX(4)
    ) uut (
        .clk(clk),
        .reset_n(reset_n),
        .btn(btn),
        .clean(clean)
    );

    always #5 clk = ~clk;

    task drive;
        input value;
        input integer cycles;
        begin
            @(negedge clk);
            btn = value;
            repeat (cycles) @(posedge clk);
            #1;
        end
    endtask

    task check;
        input expected;
        begin
            tests = tests + 1;

            if (clean !== expected) begin
                errors = errors + 1;

                $display("FAIL: clean=%b expected=%b",
                         clean, expected);
            end
            else begin
                $display("PASS: clean=%b", clean);
            end
        end
    endtask

    initial begin

        #20;
        reset_n = 1;

        // Initial output
        drive(0, 8);
        check(0);

        // Button bouncing
        drive(1, 1);
        check(0);

        drive(0, 1);
        check(0);

        drive(1, 2);
        check(0);

        drive(0, 8);
        check(0);

        // Stable button press
        drive(1, 8);
        check(1);

        // Button remains pressed
        drive(1, 8);
        check(1);

        // Release bouncing
        drive(0, 1);
        check(1);

        drive(1, 1);
        check(1);

        drive(0, 2);
        check(1);

        drive(1, 8);
        check(1);

        // Stable button release
        drive(0, 8);
        check(0);

        // Press again
        drive(1, 8);
        check(1);

        // Reset
        @(negedge clk);
        reset_n = 0;
        #1;
        check(0);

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