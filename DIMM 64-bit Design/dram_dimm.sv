`include "dram_rank.sv"

module dram_dimm (
    input  logic         clk,
    input  logic         rst_n,

    // DRAM control signals (shared)
    input  logic         CS_n,
    input  logic         RAS_n,
    input  logic         CAS_n,
    input  logic         WE_n,

    // Addressing signals
    input  logic [2:0]   bank_addr,
    input  logic [2:0]   row_addr,
    input  logic [2:0]   col_addr,

    // Rank selector (0 or 1)
    input  logic         rank_select,

    // 64-bit bidirectional data bus
    inout  logic [63:0]  data_bus,

    // Controller specifies whether to read or write
    input  logic         read_enable,
    input  logic         write_enable
);

    // Internal control wires for each rank
    logic CSn_rank0, CSn_rank1;

    // Only one rank is active at a time
    assign CSn_rank0 = CS_n | rank_select;   // Active only if rank_select == 0
    assign CSn_rank1 = CS_n | ~rank_select;  // Active only if rank_select == 1

    // Instantiate Rank 0
    dram_rank rank0 (
        .clk(clk),
        .rst_n(rst_n),
        .CS_n(CSn_rank0),
        .RAS_n(RAS_n),
        .CAS_n(CAS_n),
        .WE_n(WE_n),
        .bank_addr(bank_addr),
        .row_addr(row_addr),
        .col_addr(col_addr),
        .data_bus(data_bus),
        .read_enable(read_enable),
        .write_enable(write_enable)
    );

    // Instantiate Rank 1
    dram_rank rank1 (
        .clk(clk),
        .rst_n(rst_n),
        .CS_n(CSn_rank1),
        .RAS_n(RAS_n),
        .CAS_n(CAS_n),
        .WE_n(WE_n),
        .bank_addr(bank_addr),
        .row_addr(row_addr),
        .col_addr(col_addr),
        .data_bus(data_bus),
        .read_enable(read_enable),
        .write_enable(write_enable)
    );

endmodule
