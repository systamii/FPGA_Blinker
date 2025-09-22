module top #(
    parameter BLINK_INTERVAL = 12000000     // CLK freq is 12MHz
)(
    input logic clk,
    output logic LED,
    output logic RGB_R,
    output logic RGB_G,
    output logic RGB_B
);

    // Define state variable values
    localparam RED = 3'b000;
    localparam YELLOW = 3'b001;
    localparam GREEN = 3'b010;
    localparam CYAN = 3'b011;
    localparam BLUE = 3'b100;
    localparam MAGENTA = 3'b101;
    localparam PAUSE_TIME = BLINK_INTERVAL / 6;

    // Declare state variables
    logic [2:0] current_state = RED;
    logic [2:0] next_state;

    
    //Timing logic for making each phase last 2,000,000 clock cycles

    localparam int COUNT_W = (PAUSE_TIME > 1) ? $clog2(PAUSE_TIME) : 1;
    logic [COUNT_W-1:0] count = '0;
    logic pause_done;

    // Declare next output variables
    logic next_red, next_green,next_blue;
    assign RGB_R = ~red;
    assign RGB_G = ~green;
    assign RGB_B = ~blue;
    assign LED = 1'b1;

    // Register the next state of the FSM
    always_ff @(posedge clk)
        current_state <= next_state;

    // Compute the next state of the FSM
    always_comb begin
        next_state = current_state;
        case (current_state)
            RED:
                if (pause_done)
                    next_state = YELLOW;
                else
                    next_state = RED;
            YELLOW:
                if (pause_done)
                    next_state = GREEN;
                else
                    next_state = YELLOW;
            GREEN:
                if (pause_done)
                    next_state = CYAN;
                else
                    next_state = GREEN;
            CYAN:
                if (pause_done)
                    next_state = BLUE;
                else
                    next_state = CYAN;
            BLUE:
                if (pause_done)
                    next_state = MAGENTA;
                else
                    next_state = BLUE;
            MAGENTA:
                if (pause_done)
                    next_state = RED;
                else
                    next_state = MAGENTA;
        endcase
    end

    // Register the FSM outputs
    always_ff @(posedge clk) begin
        red <= next_red;
        yellow <= next_yellow;
        green <= next_green;
        cyan <= next_cyan;
        blue <= next_blue;
        magenta <= next_magenta;
    end

    // Compute next output values
    always_comb begin
        next_red = 1'b0;
        next_green = 1'b0;
        next_blue = 1'b0;

        unique case (current_state)
            RED:    next_red = 1'b1;
            YELLOW: begin 
                        next_red = 1'b1; 
                        next_green = 1'b1;
                    end
            GREEN:  next_green = 1'b1;
            CYAN:   begin
                        next_green = 1'b1; 
                        next_blue = 1'b1;
                    end
            BLUE:   next_blue  = 1'b1;
            MAGENTA:begin
                        next_red = 1'b1; 
                        next_blue = 1'b1;
                    end
            default:next_red   = 1'b1;
        endcase
    end

    always_ff @(posedge clk) begin
        if (count == PAUSE_TIME - 1)
            count <= '0;
        else
            count <= count + 1;
    end

    assign pause_done = (count == PAUSE_TIME - 1);


endmodule

