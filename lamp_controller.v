//----------------------------------------------------------
// Project Name	: Rensas RTL coding training, DesignWS_P1
//		: lamp_controller 
// File Name	: lamp_controller.v
// Module Name	: lamp_controller
// Function	: this logic flash lamps in sequence at evry clock rise time
//		  lamp will go up and down.
// Author	: Wang Zi-yuan
//----------------------------------------------------------
// History
// Version	Date		Author		Description
// ver.1.0	2024.12.11	Wang Zi-yuan	New creation
// ver.1.1	2024.12.11	Wang Zi-yuan	Fix the logic
// ver.1.2	2024.12.19	Wang Zi-yuan	Fix accroding to the mail
// ver.1.3	2025.1.9	Wang Zi-yuan	Fix accroding to the mail
// ver.1.4	2025.1.22	Wang Zi-yuan	Fixed
// ver 1.5	2025.1.31	Wang Zi-yuan	Fixed
// ver.1.6	2025.2.7	Wang Zi-yuan	Fixed
//----------------------------------------------------------
module lamp_controller(
    input clk,						// Clock signal
    input reset,					// Reset signal
    input flick,					// Trigger signal
    output reg [12:0] lamp				// States of lamps
);

    // parameters
    parameter ALL_ZERO = 13'b0000000000000 ;		// Initial state
    parameter ZERO_BIT = 13'b0000000000001 ;		// Flash the 0 bit
    parameter HIGH_BIT = 13'b1000000000000 ;		// Arrive top
    parameter FOURTH_BIT = 13'b0000000010000 ;		// Back to 4th bit
    parameter EIGHTH_BIT = 13'b0000100000000 ;		// Up to 8th bit

    parameter INTL = 4'd0;				// Initial state
    parameter PREPARE_TO_FLASH = 4'd1 ;			// Turn on the 0 bit
    parameter FIRST_UP = 4'd2 ;				// Up to 12
    parameter FIRST_DOWN = 4'd3 ;			// Back to 4
    parameter SECOND_UP = 4'd4 ;			// Up to 8
    parameter SECOND_DOWN = 4'd5 ;			// Return 0
    parameter UP_TO_FOURTH = 4'd6 ;			// Up to 4 again
    parameter RETURN_ZERO = 4'd7 ;			// Return 0 again
    parameter STOP = 4'd8 ;				// Prepare for stop

    parameter MOVE_LEFT = 2'd0;
    parameter MOVE_RIGHT = 2'd1;
    parameter MOVE_ALL_ZERO = 2'd2;
    parameter MOVE_ZERO_BIT = 2'd3;

    wire clk;						// Wire declaration
    wire reset;
    wire flick;

    reg [7:0]  state;					// States
    reg [7:0]  next_state;				// Next State
    reg [1:0]  move;					// Bit moving state
    reg [12:0] next_lamp ;

    always @(posedge clk or posedge reset) begin	// FF block
	if (reset) begin
            lamp <= ALL_ZERO;				// All lamps off while reset
            state <= INTL;				// Reset state
	end

	else begin
            lamp <= next_lamp;                          // lamp update
	    state <= next_state;			// State update
	end

    end

    always @* begin					// non FF
        case(state)
            INTL: begin
		if (flick == 1) begin
		    next_state = PREPARE_TO_FLASH;	// Move to the next state
		    move = MOVE_ZERO_BIT;
		end
		else begin
		    next_state = INTL;			// Stay INTL
		    move = MOVE_ALL_ZERO;

		end
            end

            PREPARE_TO_FLASH: begin
		next_state = FIRST_UP;			// Move to the next state
		move = MOVE_LEFT;
            end

            FIRST_UP: begin
                if (lamp == HIGH_BIT) begin		// Arrive #12
                    next_state = FIRST_DOWN;		// Move to the next state
		    move = MOVE_RIGHT;
                end
		else begin
                    next_state = FIRST_UP;		// Stay in the current state
		    move = MOVE_LEFT;
                end
            end

            FIRST_DOWN: begin
                if (lamp == FOURTH_BIT) begin		// Arrive 4
                    next_state = SECOND_UP;		// Move to the next state
		    move = MOVE_LEFT;
                end
		else begin
                    next_state = FIRST_DOWN;		// Stay in the current state
		    move = MOVE_RIGHT;
                end
            end

            SECOND_UP: begin
                if (lamp == EIGHTH_BIT) begin		// Arrive #8
                    next_state = SECOND_DOWN;		// Move to the next state
		    move = MOVE_RIGHT;
                end
		else begin
                    next_state = SECOND_UP;		// Stay in the current state
		    move = MOVE_LEFT;
                end
            end

            SECOND_DOWN: begin
                if (lamp == ZERO_BIT ) begin		// Arrive #0
                    next_state = UP_TO_FOURTH;		// Move to the next state
		    move = MOVE_LEFT;
                end
		else begin
                    next_state = SECOND_DOWN;		// Stay in the current state
		    move = MOVE_RIGHT;
                end
            end

            UP_TO_FOURTH: begin
                if (lamp == FOURTH_BIT ) begin		// Arrive #4
                    next_state = RETURN_ZERO;		// Move to the next state
		    move = MOVE_RIGHT;
                end
		else begin
                    next_state = UP_TO_FOURTH;		// Stay in the current state
		    move = MOVE_LEFT;
                end
            end

            RETURN_ZERO: begin
                if (lamp == ZERO_BIT ) begin		// Return #0
                    next_state = INTL;			// Return to initial state
		    move = MOVE_ALL_ZERO;
                end
		else begin
                    next_state = RETURN_ZERO;		// Stay in the current state
		    move = MOVE_RIGHT;
                end
            end

            default: begin
                    next_state = INTL;                  // Return to initial state
                    move = MOVE_ALL_ZERO;
            end

        endcase

        case(move)
	    MOVE_LEFT: next_lamp = lamp << 1;		// Move bit to the left
	    MOVE_RIGHT: next_lamp = lamp >> 1;		// Move bit to the right
	    MOVE_ALL_ZERO: next_lamp = ALL_ZERO;	// Reset the bits
	    MOVE_ZERO_BIT: next_lamp = ZERO_BIT;	// Refer to "PREPARE_TO_FLASH"
	    default: next_lamp = lamp;
        endcase

    end
endmodule
