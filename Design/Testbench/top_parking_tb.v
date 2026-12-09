`timescale 1ns / 1ps

module top_parking_tb;

    reg clk = 0;
    reg btnL = 0;
    reg btnR = 0;
    reg btnC = 1;

    wire [7:0] an;
    wire [6:0] sseg;
    wire dp;

    integer errors = 0;
    integer tests = 0;

    top_parking #(
        .DEBOUNCE_MAX(4),
        .REFRESH_MAX(4)
    ) uut (
        .clk(clk),
        .btnL(btnL),
        .btnR(btnR),
        .btnC(btnC),
        .an(an),
        .sseg(sseg),
        .dp(dp)
    );

    always #5 clk = ~clk;

    task check;
        input [1:0] buttons;
        input [7:0] expected;

        begin
            @(negedge clk);

            {btnL, btnR} = buttons;

            repeat (10) @(posedge clk);
            #1;

            tests = tests + 1;

            if (uut.count !== expected) begin
                errors = errors + 1;

                $display("FAIL: ab=%b count=%d expected=%d",
                         buttons, uut.count, expected);
            end
            else begin
                $display("PASS: ab=%b count=%d",
                         buttons, uut.count);
            end
        end
    endtask

    task check_display;
        input [6:0] expected_ones;

        reg [2:0] seen;
        reg valid;

        begin
            seen = 0;
            valid = 1;

            repeat (12) begin

                @(posedge clk);
                #1;

                case (an)

                    8'b11111110: begin
                        seen[0] = 1;

                        if (sseg !== expected_ones)
                            valid = 0;
                    end

                    8'b11111101: begin
                        seen[1] = 1;

                        if (sseg !== 7'h40)
                            valid = 0;
                    end

                    8'b11111011: begin
                        seen[2] = 1;

                        if (sseg !== 7'h40)
                            valid = 0;
                    end

                    default: valid = 0;

                endcase

                if (dp !== 1'b1)
                    valid = 0;

            end

            tests = tests + 1;

            if (!valid || seen !== 3'b111) begin
                errors = errors + 1;
                $display("FAIL: Display");
            end
            else begin
                $display("PASS: Display count=%d", uut.count);
            end
        end
    endtask

    initial begin

        #20;
        btnC = 0;

        // Initial parking lot
        check(2'b00, 0);
        check_display(7'h40);

        // First car enters
        $display("--- FIRST CAR ENTERS ---");

        check(2'b10, 0);
        check(2'b11, 0);
        check(2'b01, 0);
        check(2'b00, 1);

        check_display(7'h79);

        // Second car enters
        $display("--- SECOND CAR ENTERS ---");

        check(2'b10, 1);
        check(2'b11, 1);
        check(2'b01, 1);
        check(2'b00, 2);

        check_display(7'h24);

        // Pedestrian at sensor A
        $display("--- PEDESTRIAN A ---");

        check(2'b10, 2);
        check(2'b00, 2);

        // Pedestrian at sensor B
        $display("--- PEDESTRIAN B ---");

        check(2'b01, 2);
        check(2'b00, 2);

        // Invalid sequence
        $display("--- INVALID SEQUENCE ---");

        check(2'b11, 2);
        check(2'b10, 2);
        check(2'b00, 2);

        // First car exits
        $display("--- FIRST CAR EXITS ---");

        check(2'b01, 2);
        check(2'b11, 2);
        check(2'b10, 2);
        check(2'b00, 1);

        check_display(7'h79);

        // Second car exits
        $display("--- SECOND CAR EXITS ---");

        check(2'b01, 1);
        check(2'b11, 1);
        check(2'b10, 1);
        check(2'b00, 0);

        check_display(7'h40);

        // Prevent underflow
        $display("--- PREVENT UNDERFLOW ---");

        check(2'b01, 0);
        check(2'b11, 0);
        check(2'b10, 0);
        check(2'b00, 0);

        // Car enters before reset
        check(2'b10, 0);
        check(2'b11, 0);
        check(2'b01, 0);
        check(2'b00, 1);

        // Reset parking lot
        $display("--- RESET ---");

        @(negedge clk);
        btnC = 1;

        repeat (5) @(posedge clk);

        @(negedge clk);
        btnC = 0;

        check(2'b00, 0);
        check_display(7'h40);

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