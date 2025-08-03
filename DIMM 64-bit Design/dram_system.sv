`include "dram_dimm.sv"

module dram_system (
    input  logic         clk,
    input  logic         rst_n,

    // Logical address (chan/dimm/rank/bank/row/col)
    input  logic [11:0]  address,

    // DRAM control signals
    input  logic         CS_n,
    input  logic         RAS_n,
    input  logic         CAS_n,
    input  logic         WE_n,

    // Shared data bus
    inout  logic [63:0]  data_bus,

    // Operation type
    input  logic         read_enable,
    input  logic         write_enable
);

    // Address decoding
    logic        chan_sel;
    logic        dimm_sel;
    logic        rank_sel;
    logic [2:0]  bank_addr;
    logic [2:0]  row_addr;
    logic [2:0]  col_addr;

    assign chan_sel  = address[11];       // Bit 11
    assign dimm_sel  = address[10];       // Bit 10
    assign rank_sel  = address[9];        // Bit 9
    assign bank_addr = address[8:6];      // Bits 8-6
    assign row_addr  = address[5:3];      // Bits 5-3
    assign col_addr  = address[2:0];      // Bits 2-0

    // Internal wires to connect 4 DIMMs (2 per channel)
    logic [1:0] cs_dimm;      // DIMM 0 and 1
    logic [1:0] cs_dimm_ch1;  // DIMM 2 and 3

    // DIMM control logic: activate only one DIMM
    assign cs_dimm[0]     = ~(~CS_n & ~chan_sel & ~dimm_sel);  // Channel 0, DIMM 0
    assign cs_dimm[1]     = ~(~CS_n & ~chan_sel &  dimm_sel);  // Channel 0, DIMM 1
    assign cs_dimm_ch1[0] = ~(~CS_n &  chan_sel & ~dimm_sel);  // Channel 1, DIMM 0
    assign cs_dimm_ch1[1] = ~(~CS_n &  chan_sel &  dimm_sel);  // Channel 1, DIMM 1

    // Channel 0
    dram_dimm dimm0 (
        .clk(clk),
        .rst_n(rst_n),
        .CS_n(cs_dimm[0]),
        .RAS_n(RAS_n),
        .CAS_n(CAS_n),
        .WE_n(WE_n),
        .bank_addr(bank_addr),
        .row_addr(row_addr),
        .col_addr(col_addr),
        .rank_select(rank_sel),
        .data_bus(data_bus),
        .read_enable(read_enable),
        .write_enable(write_enable)
    );

    dram_dimm dimm1 (
        .clk(clk),
        .rst_n(rst_n),
        .CS_n(cs_dimm[1]),
        .RAS_n(RAS_n),
        .CAS_n(CAS_n),
        .WE_n(WE_n),
        .bank_addr(bank_addr),
        .row_addr(row_addr),
        .col_addr(col_addr),
        .rank_select(rank_sel),
        .data_bus(data_bus),
        .read_enable(read_enable),
        .write_enable(write_enable)
    );

    // Channel 1
    dram_dimm dimm2 (
        .clk(clk),
        .rst_n(rst_n),
        .CS_n(cs_dimm_ch1[0]),
        .RAS_n(RAS_n),
        .CAS_n(CAS_n),
        .WE_n(WE_n),
        .bank_addr(bank_addr),
        .row_addr(row_addr),
        .col_addr(col_addr),
        .rank_select(rank_sel),
        .data_bus(data_bus),
        .read_enable(read_enable),
        .write_enable(write_enable)
    );

    dram_dimm dimm3 (
        .clk(clk),
        .rst_n(rst_n),
        .CS_n(cs_dimm_ch1[1]),
        .RAS_n(RAS_n),
        .CAS_n(CAS_n),
        .WE_n(WE_n),
        .bank_addr(bank_addr),
        .row_addr(row_addr),
        .col_addr(col_addr),
        .rank_select(rank_sel),
        .data_bus(data_bus),
        .read_enable(read_enable),
        .write_enable(write_enable)
    );

endmodule
