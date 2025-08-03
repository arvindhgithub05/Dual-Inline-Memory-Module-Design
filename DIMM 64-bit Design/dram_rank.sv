`include "dram_chip.sv"

module dram_rank (
    input  logic         clk,
    input  logic         rst_n,

    // DRAM control signals (shared across all 8 chips)
    input  logic         CS_n,
    input  logic         RAS_n,
    input  logic         CAS_n,
    input  logic         WE_n,

    // Addressing signals
    input  logic [2:0]   bank_addr,
    input  logic [2:0]   row_addr,
    input  logic [2:0]   col_addr,

    // 64-bit bidirectional data bus
    inout  logic [63:0]  data_bus,

    // Control to determine bus direction
    input  logic         read_enable,
    input  logic         write_enable
);

    // Internal 8-bit buses per chip to connect to slices of the 64-bit bus
    wire [7:0] chip_data_bus [7:0];

    // Assign each 8-bit segment of the 64-bit data bus to a chip
    genvar i;
    generate
        for (i = 0; i < 8; i++) begin : gen_dram_chips

            // Tri-state connection: if read_enable and selected, chip drives its 8-bit slice
            assign data_bus[i*8 +: 8] = (read_enable && !CS_n && !RAS_n && !CAS_n && WE_n)
                                        ? chip_data_bus[i] : 8'bz;

            // When writing, drive chip_data_bus from data_bus slice
            // Data bus direction is determined externally by controller
            // Chip sees it as inout but will only read/write when enabled
            dram_chip chip (
                .clk(clk),
                .rst_n(rst_n),
                .CS_n(CS_n),
                .RAS_n(RAS_n),
                .CAS_n(CAS_n),
                .WE_n(WE_n),
                .bank_addr(bank_addr),
                .row_addr(row_addr),
                .col_addr(col_addr),
                .data_bus(chip_data_bus[i]),
                .read_enable(read_enable),
                .write_enable(write_enable)
            );

        end
    endgenerate

endmodule

/*
generate block  :	Instantiates 8 chips
data_bus split  :	Sliced into 8 × 8-bit chunks for 8 chips
Tri-state logic :	Each chip only drives its slice when read_enable is active
Data reception  :	During write, data_bus drives each chip’s data_bus input
*/
