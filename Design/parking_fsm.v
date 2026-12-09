`timescale 1ns / 1ps

module parking_fsm(
    input clk,
    input reset_n,
    input a,
    input b,
    output reg car_enter,
    output reg car_exit
);

    localparam IDLE     = 3'd0,
               ENTER_A  = 3'd1,
               ENTER_AB = 3'd2,
               ENTER_B  = 3'd3,
               EXIT_B   = 3'd4,
               EXIT_AB  = 3'd5,
               EXIT_A   = 3'd6,
               INVALID  = 3'd7;

    reg [2:0] state;

    wire [1:0] sensors;
    assign sensors = {a, b};

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            state <= IDLE;
            car_enter <= 0;
            car_exit <= 0;
        end
        else begin

            car_enter <= 0;
            car_exit <= 0;

            case (state)

                IDLE: begin
                    case (sensors)
                        2'b00: state <= IDLE;
                        2'b10: state <= ENTER_A;
                        2'b01: state <= EXIT_B;
                        2'b11: state <= INVALID;
                    endcase
                end

                ENTER_A: begin
                    case (sensors)
                        2'b10: state <= ENTER_A;
                        2'b11: state <= ENTER_AB;
                        2'b00: state <= IDLE;
                        default: state <= INVALID;
                    endcase
                end

                ENTER_AB: begin
                    case (sensors)
                        2'b11: state <= ENTER_AB;
                        2'b01: state <= ENTER_B;
                        2'b00: state <= IDLE;
                        default: state <= INVALID;
                    endcase
                end

                ENTER_B: begin
                    case (sensors)
                        2'b01: state <= ENTER_B;
                        2'b00: begin
                            state <= IDLE;
                            car_enter <= 1;
                        end
                        default: state <= INVALID;
                    endcase
                end

                EXIT_B: begin
                    case (sensors)
                        2'b01: state <= EXIT_B;
                        2'b11: state <= EXIT_AB;
                        2'b00: state <= IDLE;
                        default: state <= INVALID;
                    endcase
                end

                EXIT_AB: begin
                    case (sensors)
                        2'b11: state <= EXIT_AB;
                        2'b10: state <= EXIT_A;
                        2'b00: state <= IDLE;
                        default: state <= INVALID;
                    endcase
                end

                EXIT_A: begin
                    case (sensors)
                        2'b10: state <= EXIT_A;
                        2'b00: begin
                            state <= IDLE;
                            car_exit <= 1;
                        end
                        default: state <= INVALID;
                    endcase
                end

                INVALID: begin
                    if (sensors == 2'b00)
                        state <= IDLE;
                    else
                        state <= INVALID;
                end

                default: state <= IDLE;

            endcase
        end
    end

endmodule