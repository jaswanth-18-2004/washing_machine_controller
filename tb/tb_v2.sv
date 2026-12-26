`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.12.2026 11:39:15
// Design Name: 
// Module Name: tb_v2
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


module tb_v2;
    logic clk = 0, reset = 1, start = 0, door_closed = 1;
    logic [1:0] mode = 1;
    logic fill_water, wash, drain, rinse, spin, done;
    logic [5:0] exp;
    int pos = 0, w = 7, r = 6, m = 1, errors = 0, pauses = 0;
    int completed[3];

    washing_machine_v2 dut (.*);

    always #5 clk = ~clk;

    // Drive one clock, then compare with the expected output
    task step(input logic rst, st, door, input logic [1:0] md);
        int total;
        bit hold;
        @(negedge clk);
        reset = rst; start = st; door_closed = door; mode = md;

        @(posedge clk);
        if (rst) pos = 0;
        total = 5 + w + 3 + r + 4;
        hold  = !door && pos >= 1 && pos <= total;

        if      (pos == 0 || hold)      exp = 6'b000000;
        else if (pos <= 5)              exp = 6'b100000;
        else if (pos <= 5 + w)          exp = 6'b010000;
        else if (pos <= 8 + w)          exp = 6'b001000;
        else if (pos <= 8 + w + r)      exp = 6'b000100;
        else if (pos <= total)          exp = 6'b000010;
        else                            exp = 6'b000001;

        if ({fill_water, wash, drain, rinse, spin, done} !== exp) begin
            errors++;
            $display("FAIL at %0t pos=%0d", $time, pos);
        end

        if (hold) pauses++;
        if (pos == total + 1) completed[m]++;

        if (rst) pos = 0;
        else if (pos == 0) begin
            if (st && door) begin
                pos = 1;
                m = (md == 3) ? 1 : md;
                w = (md == 0) ? 4 : (md == 2) ? 10 : 7;
                r = (md == 0) ? 3 : (md == 2) ? 8 : 6;
            end
        end
        else if (pos == total + 1) pos = 0;
        else if (!hold) pos++;
    endtask

    initial begin
        // Directed: one full cycle in each mode
        step(1, 0, 1, 1);
        for (int i = 0; i < 3; i++) begin
            step(0, 1, 1, i);
            repeat (40) step(0, 0, 1, i);
        end

        // Directed: door open in the middle of a wash
        step(0, 1, 1, 1);
        repeat (8)  step(0, 0, 1, 1);
        repeat (5)  step(0, 0, 0, 1);
        repeat (30) step(0, 0, 1, 1);

        // Random
        repeat (5000)
            step($urandom_range(1, 200) == 1,
                 $urandom_range(1, 100) <= 30,
                 $urandom_range(1, 100) <= 95,
                 $urandom_range(0, 3));

        $display("quick=%0d normal=%0d heavy=%0d paused_clocks=%0d",
                 completed[0], completed[1], completed[2], pauses);
        if (errors == 0) $display("TEST PASSED");
        else             $display("TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
