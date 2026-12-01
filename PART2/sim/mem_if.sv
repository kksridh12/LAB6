`timescale 1ns/1ps

interface mem_if #(parameter ADDR_WIDTH = 10, DATA_WIDTH = 32)
(
    input logic clk,
    input logic reset
);
    logic [ADDR_WIDTH-1:0] addr0;
    logic [ADDR_WIDTH-1:0] addr1;

    logic [DATA_WIDTH-1:0] rdata0;
    logic [DATA_WIDTH-1:0] rdata1;

    logic [DATA_WIDTH-1:0] wdata0;
    logic [DATA_WIDTH-1:0] wdata1;

    logic read_enable;
    logic write_enable0;
    logic write_enable1;
endinterface
