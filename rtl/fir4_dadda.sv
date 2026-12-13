// ECE260A Lab 3 -- Option 3: Dadda tree
// 4-tap, w-bit unsigned FIR (unit coefficients): s = ar + br + cr + dr
// Same ports and input/output registers as the course reference designs.
//
// The four operands form a dot matrix with 4 bits in each column. Dadda's
// method reduces the column height in stages following the Dadda sequence
// (2, 3, 4, 6, 9, ...), using as few adders as possible in each stage:
//   Stage 1: height 4 -> 3   (bit 0: half adder; bits 1..w-1: full adder)
//   Stage 2: height 3 -> 2   (bit 0: half adder; bits 1..w-1: full adder)
// A carry-propagate adder (CPA) then adds the final two rows.
// Carries from column i move into column i+1 of the SAME stage, which is
// why every column above bit 0 has one extra bit to absorb.
module fir4_dadda #(parameter w=16)(
  input                clk,
                       reset,
  input        [w-1:0] a,      // serial input -- filter sums 4 consecutive values
  output logic [w+1:0] s);     // sum of 4 most recent values of a

  logic [w-1:0] ar, br, cr, dr;        // input delay line

  // full adder and half adder: return {carry, sum}
  function automatic logic [1:0] fa(input logic x, y, z);
    return {(x & y) | (x & z) | (y & z), x ^ y ^ z};
  endfunction
  function automatic logic [1:0] ha(input logic x, y);
    return {x & y, x ^ y};
  endfunction

// ---------------- combinational adder ----------------
  // stage 1 outputs: three rows u, v, z  (height 3)
  logic [w-1:0] u, v;
  logic [w  :0] z;
  logic [w  :0] k;                     // stage 1 carries, k[i] has weight 2^i
  // stage 2 outputs: two rows x, y      (height 2)
  logic [w  :0] x, y;
  logic [w  :0] m;                     // stage 2 carries
  logic [w+1:0] sum;

  always_comb begin
    // ---- stage 1: 4 -> 3 ----
    {k[1], u[0]} = ha(ar[0], br[0]);   // bit 0: 4 bits, need 3 -> one HA
    v[0] = dr[0];
    z[0] = cr[0];
    for (int i=1; i<w; i++) begin      // bits 1..w-1: 4 bits + 1 carry -> one FA
      {k[i+1], u[i]} = fa(ar[i], br[i], cr[i]);
      v[i] = dr[i];
      z[i] = k[i];
    end
    z[w] = k[w];                       // bit w: just the top carry

    // ---- stage 2: 3 -> 2 ----
    {m[1], x[0]} = ha(u[0], v[0]);     // bit 0: 3 bits, need 2 -> one HA
    y[0] = z[0];
    for (int i=1; i<w; i++) begin      // bits 1..w-1: 3 bits + 1 carry -> one FA
      {m[i+1], x[i]} = fa(u[i], v[i], z[i]);
      y[i] = m[i];
    end
    x[w] = z[w];                       // bit w: stage 1 carry + stage 2 carry
    y[w] = m[w];

    // final carry-propagate adder
    sum = x + y;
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
