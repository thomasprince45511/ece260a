// ECE260A Lab 3 -- Option 4: Behavioral sum, architecture chosen by Design Compiler
// 4-tap, w-bit unsigned FIR (unit coefficients): s = ar + br + cr + dr
// Same ports and input/output registers as the course reference designs.
//
// The whole 4-operand sum is one behavioral expression. Design Compiler
// recognizes it as a multi-operand addition and picks the implementation
// itself from its DesignWare library (for example a carry-save tree plus a
// fast final adder), sized to meet the clock constraint.
module fir4_dc #(parameter w=16)(
  input                clk,
                       reset,
  input        [w-1:0] a,      // serial input -- filter sums 4 consecutive values
  output logic [w+1:0] s);     // sum of 4 most recent values of a

  logic [w-1:0] ar, br, cr, dr;        // input delay line

// ---------------- combinational adder ----------------
  logic [w+1:0] sum;
  always_comb
    sum = ar + br + cr + dr;           // 18-bit context: no overflow

// ---------------- sequential logic -- standardized for everyone ----------------
  always_ff @(posedge clk)
    if(reset) begin
      ar <= 'b0;
      br <= 'b0;
      cr <= 'b0;
      dr <= 'b0;
      s  <= 'b0;
    end
    else begin
      ar <= a;
      br <= ar;
      cr <= br;
      dr <= cr;
      s  <= sum;
    end

endmodule
