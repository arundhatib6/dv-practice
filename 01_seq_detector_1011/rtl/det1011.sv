module det1011 (input logic clk, rst, in, output logic det);
  typedef enum logic [2:0] {A, B, C, D, E} state_t;
  state_t state, nxt;


  // 1. state register (a flop): reset to A, otherwise take nxt
  always_ff @(posedge clk) begin
    if (rst) state <= A;
    else     state <= nxt;
  end


  // 2. next-state logic (combinational): a case on state,
  //    one line per state, using your table. Don't forget a default.
  always_comb begin
  
    nxt = state;
    case (state)  //from table btw (state diagram)

      A: nxt = in ? B :A ;
      B: nxt = in ? B : C ;
      C: nxt = in ? D : A ;
      D: nxt = in ? E :C ;
      E: nxt = in ? B :C ;
      default: nxt = A;
    endcase

  end
  // 3. output: det is 1 only in state E

  assign det = (state == E);
endmodule
