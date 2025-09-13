//----------------------------------------------------------
// Project Name	: Rensas RTL coding training, DesignWS_P1
//		: tb_lamp_controller 
// File Name	: tb_lamp_controller.v
// Module Name	: tb_lamp_controller
// Function	: The test bench file of "lamp_controller.v".
// Author	: Wang Zi-yuan
//----------------------------------------------------------
// History
// Version	Date		Author		Description
// ver.1.0	2024.12.11	Wang Zi-yuan	New creation
// ver.1.1	2024.12.11	Wang Zi-yuan	Fix the logic
// ver.1.2	2024.12.19	Wang Zi-yuan	Fix accroding to the mail
// ver.1.3	2025.1.22	Wang Zi-yuan	Fixed
// ver.1.4	2025.2.7	Wang Zi-yuan	Display the state
//----------------------------------------------------------
`timescale 1ns / 1ns
module tb_lamp_controller;
    reg clk;           // Clock signal
    reg reset;         // Reset signal
    reg flick;         // Flick signal
    wire [12:0] lamp;  // Lamp outputs

    lamp_controller uut (
        .clk(clk),
        .reset(reset),
        .flick(flick),
        .lamp(lamp)
    );
    
    always begin
        #5 clk = ~clk;	// 10ns period clock
    end
always @ (negedge clk) begin
        $display("At time %t, reset = %b, flick = %b, lamp = %b, state = %x", $time, reset, flick, lamp, uut.state);
end
    initial begin
        clk = 0;
        reset = 0;
        flick = 0;	// Initialize signals

        reset = 1;	// Reset
        #10;
        reset = 0;
        #10;		// Wait
        flick = 1;	// Start
        #10;
	flick = 0;

        #200;

        reset = 1;	// Interrupting stop
        #40;
        reset = 0;
        #10;

        flick = 1;	// Restart
        #10;
        flick = 0;
        #200;
        flick = 1;	// Trigger is unavailable now
        #10;
        flick = 0;
	#250;

	flick = 1;	// Start again
        #600;

        $finish;
    end

    initial begin
	//$monitor("At time %t, reset = %b, flick = %b, lamp = %b", $time, reset, flick, lamp);
	//$display("At time %t, reset = %b, flick = %b, lamp = %b, state = %x", $time, reset, flick, lamp, uut.state);
        $fsdbDumpvars();
    end
endmodule
