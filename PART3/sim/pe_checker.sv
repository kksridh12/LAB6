
module processing_element_checker (

   input logic reset,
   input logic clk,
   input logic [`DWIDTH-1:0] in_a,
   input logic [`DWIDTH-1:0] in_b,

   output logic [`DWIDTH-1:0] out_a,
   output logic [`DWIDTH-1:0] out_b,
   output logic [`DWIDTH-1:0] out_c
);

   property inout_check (in,out);
      @(posedge clk) disable_iff (reset)
      (1) |-> in ##1 out;
   endproperty

   property out_check (ina,inb,outc);
      @(posedge clk) disable_iff (reset)
      $changed(ina) || $changed(inb) |-> ##2 $changed(outc);
   endproperty

   CHECK_OUT_A: assert property (inout_check(in_a,out_a)) else $error("OUT_A did not update one cycle after in_a is updated");
   CHECK_OUT_B: assert property (inout_check(in_b,out_b)) else $error("OUT_B did not update one cycle after in_b is updated");
   CHECK_OUT_C: assert property (out_check(in_a,in_b,out_c)) else $error("OUT_C did not update two cycle after in_a and in_b are updated");
   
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


