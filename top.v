module top (
  input        clk    ,
  input  [3:0] sw     ,
  input  [3:0] btn    ,
  output [7:0] led    ,
  output [7:0] seven  ,
  output [3:0] segment
);

// Signal Declarations
wire rst;
wire start;
wire pAb, pBb;
wire [1:0] X, Y;
wire [7:0] disp0, disp1, disp2, disp3;

clk_divider clk_div_inst(
  .clk_in(clk),
  .divided_clk(clk_div)
);


// Assign buttons and switches to corresponding signals

debouncer deb0(
  .clk(clk_div),
  .rst(~btn[2]),
  .noisy_in(~btn[0]),
  .clean_out(clean_button0)
);
debouncer deb1(
  .clk(clk_div),
  .rst(~btn[2]),
  .noisy_in(~btn[1]),
  .clean_out(clean_button1)
);
debouncer deb3(
  .clk(clk_div),
  .rst(~btn[2]),
  .noisy_in(~btn[3]),
  .clean_out(clean_button3)
);




assign Y     = sw[1:0];  // sw[0] and sw[1]
assign X     = sw[3:2];  // sw[2] and sw[3]

// Instantiate the battleship module
battleship u_battleship (
    .clk(clk_div),
    .rst(~btn[2]),
    .start(clean_button1),
    .X(X),
    .Y(Y),
    .pAb(clean_button3),
    .pBb(clean_button0),
    .disp0(disp0),
    .disp1(disp1),
    .disp2(disp2),
    .disp3(disp3),
    .led(led)
);

// Multiplexor to avoid multiple drivers on seven
ssd ssd_driver (
      .clk(clk),          // Use the main clock for SSD multiplexing
      .disp0(disp0),      // Data for SSD 0
      .disp1(disp1),      // Data for SSD 1
      .disp2(disp2),      // Data for SSD 2
      .disp3(disp3),      // Data for SSD 3
      .seven(seven),      // SSD segment output
      .segment(segment)   // SSD digit selector
);

endmodule