// ECE260A Lab 3 -- Option 2: Two-stage pipelined adder (2-cycle latency)
// 4-tap, w-bit unsigned FIR (unit coefficients): s = ar + br + cr + dr
// Same ports and input/output registers as the course reference designs,
// plus one pipeline register stage inside the adder.
//
//   Stage 1: ab = ar + br,  cd = cr + dr   (two w-bit ripple-carry adders)
//            -> registered into ab_r, cd_r
//   Stage 2: sum = ab_r + cd_r             (one (w+1)-bit adder) -> s
// This is the fir4rca_u reference with a pipeline register inserted
// between its two adder levels.
//
// Each clock period now only has to cover one adder instead of the whole
// 4-operand sum. The cost is 2*(w+1) extra flip-flops and one extra cycle
// of latency: s is valid one clock later than in the single-cycle designs.
module fir4_pipe2 #(parameter w=16)(
  input                clk,
                       reset,
  input        [w-1:0] a,      // serial input -- filter sums 4 consecutive values
  output logic [w+1:0] s);     // sum of 4 most recent values of a (1 cycle later)

  logic [w-1:0] ar, br, cr, dr;        // input delay line
  logic [w  :0] ab_r, cd_r;            // pipeline registers between the stages

// ---------------- stage 1: two ripple-carry adders in parallel ----------------
// Same ripple-carry loops as the fir4rca_u reference, so the only
// difference from the reference is the pipeline register after this stage.
  logic [w-1:0] rca1_s,  rca2_s;
  logic [w  :0] rca1_co, rca2_co;
  logic [w  :0] ab, cd;

  always_comb begin
    rca1_co[0] = 0;
    for(int i=0; i<w; i++)
      {rca1_co[i+1],rca1_s[i]} = ar[i]+br[i]+rca1_co[i];
  end
  always_comb begin
    rca2_co[0] = 0;
    for(int i=0; i<w; i++)
      {rca2_co[i+1],rca2_s[i]} = cr[i]+dr[i]+rca2_co[i];
  end
  always_comb begin
    ab = {rca1_co[w],rca1_s};
    cd = {rca2_co[w],rca2_s};
  end

// ---------------- stage 2: final adder (behavioral, as in the reference) ----------------
  logic [w+1:0] sum;
  always_comb
    sum = ab_r + cd_r;

// ---------------- sequential logic ----------------
  always_ff @(posedge clk)
    if(reset) begin
      ar   <= 'b0;
      br   <= 'b0;
      cr   <= 'b0;
      dr   <= 'b0;
      ab_r <= 'b0;
      cd_r <= 'b0;
      s    <= 'b0;
    end
    else begin
      ar   <= a;
      br   <= ar;
      cr   <= br;
      dr   <= cr;
      ab_r <= ab;                      // pipeline stage boundary
      cd_r <= cd;
      s    <= sum;
    end

endmodule
