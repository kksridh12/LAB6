`timescale 1ns/1ps

import uvm_pkg::*;
`include "uvm_macros.svh"
import apb_master_pkg::*;
import mem_pkg::*;
`include "../../PART1/sim/apb_test.svh"
`include "part2_env.svh"
`include "part2_test.svh"

module testbench;
    logic pclk = 0;
    logic presetn = 0;
    always #10 pclk = ~pclk;
    initial begin
        #40 presetn = 1;
    end

    apb_if apb_vif(pclk, presetn);
    mem_if a_mem_if(pclk, ~presetn);
    mem_if b_mem_if(pclk, ~presetn);
    mem_if c_mem_if(pclk, ~presetn);

    logic [15:0] prdata;
    logic pready;

    matrix_multiplication_8x8_apb dut (
        .PCLK(pclk),
        .PRESETn(presetn),
        .PADDR(apb_vif.PADDR),
        .PWRITE(apb_vif.PWRITE),
        .PSEL(apb_vif.PSEL),
        .PENABLE(apb_vif.PENABLE),
        .PWDATA(apb_vif.PWDATA),
        .PRDATA(prdata),
        .PREADY(pready),

        .a_addr_top(a_mem_if.addr0),
        .a_addr_bottom(a_mem_if.addr1),
        .b_addr_left(b_mem_if.addr0),
        .b_addr_right(b_mem_if.addr1),
        .c_addr_left(c_mem_if.addr0),
        .c_addr_right(c_mem_if.addr1),

        .a_data_top(a_mem_if.rdata0),
        .a_data_bottom(a_mem_if.rdata1),
        .b_data_left(b_mem_if.rdata0),
        .b_data_right(b_mem_if.rdata1),
        .c_data_left(c_mem_if.wdata0),
        .c_data_right(c_mem_if.wdata1),

        .c_data_available_left(c_mem_if.write_enable0),
        .c_data_available_right(c_mem_if.write_enable1),
        .a_read_enable(a_mem_if.read_enable),
        .b_read_enable(b_mem_if.read_enable)
    );

    assign apb_vif.PRDATA = prdata;
    assign apb_vif.PREADY = pready;

    initial begin
        uvm_config_db#(virtual apb_if)::set(null, "*", "apb_vif", apb_vif);
        uvm_config_db#(virtual mem_if)::set(null, "*", "a_mem_vif", a_mem_if);
        uvm_config_db#(virtual mem_if)::set(null, "*", "b_mem_vif", b_mem_if);
        uvm_config_db#(virtual mem_if)::set(null, "*", "c_mem_vif", c_mem_if);
        uvm_top.enable_print_topology = 1;
        if ($test$plusargs("UVM_CONFIG_DB_TRACE")) uvm_config_db_options::turn_on_tracing();
        run_test("part2_test");
    end

    initial begin
        $fsdbDumpfile("novas.fsdb");
        $fsdbDumpvars(0, testbench);
        $fsdbDumpvars(0, "+mda");
    end

    int debug_count = 0;

    always @(negedge pclk) begin
        if (presetn &&
            (a_mem_if.read_enable || b_mem_if.read_enable) &&
            debug_count < 20) begin

            $display("MEM_DEBUG t=%0t Aaddr=%0d,%0d Adata=%h,%h Baddr=%0d,%0d Bdata=%h,%h",
                $time,
                a_mem_if.addr0, a_mem_if.addr1,
                a_mem_if.rdata0, a_mem_if.rdata1,
                b_mem_if.addr0, b_mem_if.addr1,
                b_mem_if.rdata0, b_mem_if.rdata1);

            debug_count++;
        end
    end

    always @(negedge pclk) begin
        if (presetn) begin
            if (c_mem_if.write_enable0)
                $display("C_DEBUG t=%0t bank0 addr=%0d data=%h",
                        $time, c_mem_if.addr0, c_mem_if.wdata0);

            if (c_mem_if.write_enable1)
                $display("C_DEBUG t=%0t bank1 addr=%0d data=%h",
                        $time, c_mem_if.addr1, c_mem_if.wdata1);
        end
    end

    always @(negedge pclk) begin
        if ($time >= 960 && $time <= 1200) begin
            $display(
                "VALID_DEBUG t=%0t Acount=%0d Bcount=%0d Avalid=%b Bvalid=%b Adata=%h Bdata=%h",
                $time,
                dut.u_matmul_8x8.block_00.u_systolic_data_setup.a_mem_access_counter,
                dut.u_matmul_8x8.block_00.u_systolic_data_setup.b_mem_access_counter,
                dut.u_matmul_8x8.block_00.u_systolic_data_setup.a_data_valid,
                dut.u_matmul_8x8.block_00.u_systolic_data_setup.b_data_valid,
                a_mem_if.rdata0,
                b_mem_if.rdata0
            );
        end
    end
    
    always @(negedge pclk) begin
        if ($time >= 1100 && $time <= 1180) begin
            $display(
                "ALIGN_DEBUG t=%0t count=%0d valid=%b Aaddr=%0d Baddr=%0d Adata=%h Bdata=%h",
                $time,
                dut.u_matmul_8x8.block_00.u_systolic_data_setup.a_mem_access_counter,
                dut.u_matmul_8x8.block_00.u_systolic_data_setup.a_data_valid,
                a_mem_if.addr0,
                b_mem_if.addr0,
                a_mem_if.rdata0,
                b_mem_if.rdata0
            );
        end
    end
endmodule
