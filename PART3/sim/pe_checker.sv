
module processing_element_checker (

   input logic reset,
   input logic clk,
   input logic [`DWIDTH-1:0] in_a,
   input logic [`DWIDTH-1:0] in_b,

   input logic [`DWIDTH-1:0] out_a,
   input logic [`DWIDTH-1:0] out_b,
   input logic [`DWIDTH-1:0] out_c
);

   property inout_check (in,out);
      @(posedge clk) disable iff (reset)
      !$past(reset) |-> out==$past(in);
   endproperty

   property out_check (ina,inb,outc);
      @(posedge clk) disable iff (reset)
      (!$past(reset,1) && !$past(reset,2) && !$past(reset,3)) |-> outc == `DWIDTH'($past(outc) + $past(ina,3)*$past(inb,3));
   endproperty

   cover property (@(posedge clk) disable iff (reset)
      !$past(reset) |-> out_a==$past(in_a));

   cover property (@(posedge clk) disable iff (reset)
      !$past(reset) |-> out_b==$past(in_b));

   cover property (@(posedge clk) disable iff (reset)
      (!$past(reset,1) && !$past(reset,2) && !$past(reset,3)) |-> out_c == `DWIDTH'($past(out_c) + $past(in_a,3)*$past(in_b,3)));

   cover property (
      @(posedge clk) disable iff (reset)
      !$isunknown({in_a, in_b}));

   CHECK_OUT_A: assert property (inout_check(in_a,out_a)) else $error("OUT_A did not update one cycle after in_a is updated");
   CHECK_OUT_B: assert property (inout_check(in_b,out_b)) else $error("OUT_B did not update one cycle after in_b is updated");
   CHECK_OUT_C: assert property (out_check(in_a,in_b,out_c)) else $error("OUT_C did not update three cycle after in_a and in_b are updated");
  CHECK_NO_X: assert property (
      @(posedge clk) disable iff (reset)
      !$isunknown({in_a, in_b}))
   else $error("%m: X/Z on PE inputs, RAMs are not initialized");
endmodule

bind processing_element processing_element_checker pe_inst (
    .reset(reset),
    .clk(clk),
    .in_a(in_a),
    .in_b(in_b),
    .out_a(out_a),
    .out_b(out_b),
    .out_c(out_c)
);


