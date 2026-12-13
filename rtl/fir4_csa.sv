// ECE260A Lab 3 -- Option 1: Carry-save adder (CSA)
// 4-tap, w-bit unsigned FIR (unit coefficients): s = ar + br + cr + dr
// Same ports and input/output registers as the course reference designs.
//
// Two rows of full adders (3:2 carry-save adders) reduce the four operands
// to two numbers without propagating any carries. A single carry-propagate
// adder (CPA) then adds those two numbers.
//   Row 1: ar + br + cr -> s1, c1
//   Row 2: s1 + c1 + dr -> s2, c2
//   CPA  : s2 + c2      -> sum
module fir4_csa #(parameter w=16)(
  input                clk,
                       reset,
  input        [w-1:0] a,      // serial input -- filter sums 4 consecutive values
  output logic [w+1:0] s);     // sum of 4 most recent values of a

  logic [w-1:0] ar, br, cr, dr;        // input delay line

  // full adder: returns {carry, sum}
  function automatic logic [1:0] fa(input logic x, y, z);
    return {(x & y) | (x & z) | (y & z), x ^ y ^ z};
  endfunction

// ---------------- combinational adder ----------------
  logic [w-1:0] s1;                    // row 1 sum   (bit i has weight 2^i)
  logic [w  :0] c1;                    // row 1 carry (bit i has weight 2^i)
  logic [w  :0] s2;                    // row 2 sum
  logic [w  :0] c2;                    // row 2 carry
  logic [w+1:0] sum;

  always_comb begin
    // CSA row 1: ar + br + cr
    c1[0] = 1'b0;
    for (int i=0; i<w; i++)
      {c1[i+1], s1[i]} = fa(ar[i], br[i], cr[i]);

    // CSA row 2: s1 + c1 + dr
    c2[0] = 1'b0;
    for (int i=0; i<w; i++)
      {c2[i+1], s2[i]} = fa(s1[i], c1[i], dr[i]);
    s2[w] = c1[w];                     // only one bit at weight 2^w: no FA needed

    // final carry-propagate adder
    sum = s2 + c2;
  end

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
