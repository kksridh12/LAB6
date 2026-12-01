module matmul_8x8_checker (
   input logic                         clk,
   input logic                         reset,
   input logic                         start_mat_mul,
   input logic                         done_mat_mul,
   input logic [`AWIDTH-1:0]           address_mat_a,
   input logic [`AWIDTH-1:0]           address_mat_c,
   input logic [`ADDR_STRIDE_WIDTH-1:0] address_stride_c,
   input logic [`AWIDTH-1:0]           a_addr_top,
   input logic [`AWIDTH-1:0]           c_addr_left,
   input logic [`AWIDTH-1:0]           c_addr_right,
   input logic                         c_data_available_left,
   input logic                         c_data_available_right
);
   localparam int C_AVAIL_LAT = 27;   // start -> first C write
   localparam int DONE_LAT    = 39;   // start -> done pulse

   // 1. Assignment example: c_data_available rises exactly N cycles after start
   A_C_AVAIL_LATENCY: assert property (@(posedge clk) disable iff (reset)
      $rose(start_mat_mul) |->
         !c_data_available_left [*C_AVAIL_LAT] ##1 c_data_available_left)
      else $error("%m: c_data_available not asserted %0d cycles after start", C_AVAIL_LAT);

   C_AVAIL_LATENCY: cover property (@(posedge clk) disable iff (reset)
      $rose(start_mat_mul) |->
         !c_data_available_left [*C_AVAIL_LAT] ##1 c_data_available_left);

   // 2. done_mat_mul is a single-cycle pulse exactly DONE_LAT cycles after start
   A_DONE_LATENCY: assert property (@(posedge clk) disable iff (reset)
      $rose(start_mat_mul) |->
         !done_mat_mul [*DONE_LAT] ##1 done_mat_mul ##1 !done_mat_mul)
      else $error("%m: done_mat_mul not a 1-cycle pulse at %0d cycles", DONE_LAT);

   C_DONE_LATENCY: cover property (@(posedge clk) disable iff (reset)
      $rose(start_mat_mul) |->
         !done_mat_mul [*DONE_LAT] ##1 done_mat_mul ##1 !done_mat_mul);

   // 3. Left and right C streams run in lockstep (all 4 blocks share timing)
   A_C_LOCKSTEP: assert property (@(posedge clk) disable iff (reset)
      (c_data_available_left == c_data_available_right) &&
      (!c_data_available_left || c_addr_left == c_addr_right))
      else $error("%m: C left/right streams out of sync");

   C_LOCKSTEP: cover property (@(posedge clk) disable iff (reset)
      (c_data_available_left == c_data_available_right) &&
      (!c_data_available_left || c_addr_left == c_addr_right));

   // 5. A fetch starts at the programmed base address
   A_A_BASE_ADDR: assert property (@(posedge clk) disable iff (reset)
      $rose(start_mat_mul) |-> ##1 (a_addr_top == address_mat_a))
      else $error("%m: first A address != address_mat_a");

   C_BASE_ADDR: cover property (@(posedge clk) disable iff (reset)
      $rose(start_mat_mul) |-> ##1 (a_addr_top == address_mat_a));

endmodule

// One instance, attached to the 8x8 core inside the top-level DUT
bind matmul_8x8 matmul_8x8_checker u_mm_chk (.*);
