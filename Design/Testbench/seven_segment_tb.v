`timescale 1ns / 1ps

module seven_segment_tb;

    reg clk = 0;
    reg reset_n = 0;
    reg [7:0] count = 0;

    wire [7:0] an;
    wire [6:0] sseg;
    wire dp;

    integer errors = 0;
    integer tests = 0;

    seven_segment #(
        .REFRESH_MAX(4)
    ) uut (
        .clk(clk),
        .reset_n(reset_n),
        .count(count),
        .an(an),
        .sseg(sseg),
        .dp(dp)
    );

    always #5 clk = ~clk;

    task check;
        input [7:0] value;
        input [6:0] expected_ones;
        input [6:0] expected_tens;
        input [6:0] expected_hundreds;

        reg [6:0] expected;
        reg [2:0] seen;

        begin

            @(negedge clk);
            count = value;
            seen = 0;

            repeat (12) begin

                @(posedge clk);
                #1;

                tests = tests + 1;

                case (an)

                    8'b11111110: begin
                        expected = expected_ones;
                        seen[0] = 1;
                    end

                    8'b11111101: begin
                        expected = expected_tens;
                        seen[1] = 1;
                    end

                    8'b11111011: begin
                        expected = expected_hundreds;
                        seen[2] = 1;
                    end

                    default: expected = 7'bxxxxxxx;

                endcase

                if (sseg !== expected ||
                    dp !== 1'b1 ||
                    (an !== 8'b11111110 &&
                     an !== 8'b11111101 &&
                     an !== 8'b11111011)) begin

                    errors = errors + 1;

                    $display("FAIL: count=%d an=%b sseg=%b",
                             count, an, sseg);

                end
                else begin

                    $display("PASS: count=%d an=%b sseg=%b",
                             count, an, sseg);

                end

            end

            if (seen !== 3'b111) begin
                errors = errors + 1;
                $display("FAIL: Not all digits activated");
            end

        end

    endtask

    initial begin

        #20;
        reset_n = 1;

        // Display 000
        check(0, 7'h40, 7'h40, 7'h40);

        // Display 009
        check(9, 7'h10, 7'h40, 7'h40);

        // Display 010
        check(10, 7'h40, 7'h79, 7'h40);

        // Display 047
        check(47, 7'h78, 7'h19, 7'h40);

        // Display 068
        check(68, 7'h00, 7'h02, 7'h40);

        // Display 099
        check(99, 7'h10, 7'h10, 7'h40);

        // Display 100
        check(100, 7'h40, 7'h40, 7'h79);

        // Display 123
        check(123, 7'h30, 7'h24, 7'h79);

        // Display 255
        check(255, 7'h12, 7'h12, 7'h24);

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