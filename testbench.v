module tb;

    reg clk;
    reg reset;
    reg request;
    reg [1:0] target_floor;

    wire [1:0] current_floor;
    wire moving_up;
    wire moving_down;
    wire idle;
    wire door_open;

    elevator_controller dut (
        .clk(clk),
        .reset(reset),
        .request(request),
        .target_floor(target_floor),
        .current_floor(current_floor),
        .moving_up(moving_up),
        .moving_down(moving_down),
        .idle(idle),
        .door_open(door_open)
    );

    // Clock generation
    always #5 clk = ~clk;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb);

        clk = 0;
        reset = 1;
        request = 0;
        target_floor = 0;

        // Reset
        #10 reset = 0;

        // -------- MOVE UP TEST --------
        #10 request = 1;
            target_floor = 2'd3;
        #10 request = 0;

        // Wait until reach top
        #80;

        // -------- MOVE DOWN TEST --------
        #10 request = 1;
            target_floor = 2'd1;
        #10 request = 0;

        #100 $finish;
    end

endmodule
