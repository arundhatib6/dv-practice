module tb;
  // signals: clk, rst, in, det  (all logic)
  logic clk , rst , in , det ;
  
  
  // 1. instance: connect det1011's ports to the signals above
  //    name the instance "dut" so you can print dut.state later
  
  det1011 dut (.clk(clk) , .rst(rst) ,.in(in) , .det(det));

  // 2. clock: start clk at 0, flip it every 5 time units
  //    (two separate lines: an initial and an always)
  
  initial clk = 0;
  always #5 clk = ~clk;
    
  // 3. stimulus: one initial block, top to bottom
  //    a) the 10-bit pattern stored in a variable: 1011011011
  //    b) rst = 1, in = 0
  //    c) wait 2 clock edges, then rst = 0
  //    d) loop over the pattern from the leftmost bit (9) down to 0:
  //         put that bit on in, then wait one clock
  //    e) wait a couple more clocks so the last det can appear
  //    f) end the simulation
  
  logic [9:0] seq = 10'b1011011011;
  initial begin
    rst = 1'b1;
    in = 1'b0;
    
    repeat(2) @(negedge clk);
    
    rst = 0;
    
    for (int i = 9 ; i >=0 ; i--) begin
      in = seq[i];
      @(negedge clk);
    end
    
    repeat(3) @(negedge clk);
    $finish;
  end 
  

  // 4. monitor: on every rising clock edge, print
  //    cycle time, in, dut.state, det

  always @(posedge clk)
    $display("t=%0t in=%b state=%s det=%b", $time, in, dut.state.name(), det);
  
  
  initial begin
  	$dumpfile("dump.vcd");
  	$dumpvars(0, tb);
  end
endmodule
