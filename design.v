module elevator_controller (
    input  wire clk,
    input  wire reset,
    input  wire request,
    input  wire [1:0] target_floor,

    output reg  [1:0] current_floor,
    output reg  moving_up,
    output reg  moving_down,
    output reg  idle,
    output reg  door_open
);

    // State encoding
    parameter IDLE      = 2'b00;
    parameter MOVE_UP   = 2'b01;
    parameter MOVE_DOWN = 2'b10;

    reg [1:0] state;
    reg [1:0] next_state;

    // State register + movement (SAFE FSM)
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= IDLE;
            current_floor <= 2'd0;
        end else begin
            state <= next_state;

            // Move only if staying in move state
            if (state == MOVE_UP && next_state == MOVE_UP)
                current_floor <= current_floor + 1;
            else if (state == MOVE_DOWN && next_state == MOVE_DOWN)
                current_floor <= current_floor - 1;
        end
    end

    // Next-state logic
    always @(*) begin
        next_state = state;

        case (state)
            IDLE: begin
                if (request && target_floor > current_floor)
                    next_state = MOVE_UP;
                else if (request && target_floor < current_floor)
                    next_state = MOVE_DOWN;
            end

            MOVE_UP: begin
                if (current_floor == target_floor)
                    next_state = IDLE;
            end

            MOVE_DOWN: begin
                if (current_floor == target_floor)
                    next_state = IDLE;
            end
        endcase
    end

    // Output logic (includes door)
    always @(*) begin
        moving_up   = 0;
        moving_down = 0;
        idle        = 0;
        door_open   = 0;

        case (state)
            IDLE: begin
                idle      = 1;
                door_open = 1;
            end
            MOVE_UP: begin
                moving_up = 1;
            end
            MOVE_DOWN: begin
                moving_down = 1;
            end
        endcase
    end

endmodule
