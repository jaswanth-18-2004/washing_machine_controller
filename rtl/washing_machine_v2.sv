`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.12.2026 11:38:51
// Design Name: 
// Module Name: washing_machine_v2
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module washing_machine_v2 (
    input  logic       clk, reset, start,
    input  logic       door_closed,
    input  logic [1:0] mode,          // 0 = quick, 1 = normal, 2 = heavy
    output logic       fill_water, wash, drain, rinse, spin, done
);

    typedef enum logic [2:0] {IDLE, SOAK, WASH, DRAIN, RINSE, SPIN, COMPLETE} state_t;

    state_t     state, next_state;
    logic [3:0] timer, limit;
    logic [1:0] mode_reg;             // mode is saved when the cycle starts
    logic       paused;

    // Door open during a running cycle = pause
    assign paused = !door_closed && state != IDLE && state != COMPLETE;

    // Number of clocks for the present state
    always_comb begin
        case (state)
            SOAK:    limit = 5;
            WASH:    limit = (mode_reg == 0) ? 4 : (mode_reg == 2) ? 10 : 7;
            DRAIN:   limit = 3;
            RINSE:   limit = (mode_reg == 0) ? 3 : (mode_reg == 2) ? 8 : 6;
            SPIN:    limit = 4;
            default: limit = 1;
        endcase
    end

    always_comb begin
        next_state = state;
        if (state == IDLE) begin
            if (start && door_closed) next_state = SOAK;
        end else if (!paused && timer == limit - 1) begin
            case (state)
                SOAK:    next_state = WASH;
                WASH:    next_state = DRAIN;
                DRAIN:   next_state = RINSE;
                RINSE:   next_state = SPIN;
                SPIN:    next_state = COMPLETE;
                default: next_state = IDLE;
            endcase
        end
    end

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            state    <= IDLE;
            timer    <= 0;
            mode_reg <= 1;
        end else begin
            state <= next_state;
            if (state == IDLE) mode_reg <= mode;

            if (state != next_state || state == IDLE) timer <= 0;
            else if (!paused)                         timer <= timer + 1;
        end
    end

    // Everything switches off while paused
    assign fill_water = (state == SOAK)  && !paused;
    assign wash       = (state == WASH)  && !paused;
    assign drain      = (state == DRAIN) && !paused;
    assign rinse      = (state == RINSE) && !paused;
    assign spin       = (state == SPIN)  && !paused;
    assign done       = (state == COMPLETE);

endmodule
