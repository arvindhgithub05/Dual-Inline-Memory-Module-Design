// bank_interleaver.sv
// Extracts memory fields using bit slicing from a flat physical address
// Supports bank interleaving

module bank_interleaver #(
    parameter ADDR_WIDTH     = 30,   // total address width
    parameter COL_WIDTH      = 10,   // column width (typically cache line offset)
    parameter ROW_WIDTH      = 14,   // row width
    parameter BANK_WIDTH     = 3,    // log2(number of banks)
    parameter RANK_WIDTH     = 1,    // optional
    parameter DIMM_WIDTH     = 1,    // optional
    parameter CHANNEL_WIDTH  = 1     // optional
)(
    input  logic [ADDR_WIDTH-1:0] addr,

    output logic [COL_WIDTH-1:0]     col,
    output logic [BANK_WIDTH-1:0]    bank,
    output logic [ROW_WIDTH-1:0]     row,
    output logic [RANK_WIDTH-1:0]    rank,
    output logic [DIMM_WIDTH-1:0]    dimm,
    output logic [CHANNEL_WIDTH-1:0] channel
);

    // Assume address layout (LSB to MSB):
    // [col][bank][row][rank][dimm][channel]

    // Compute bit positions
    localparam COL_LSB     = 0;
    localparam COL_MSB     = COL_LSB + COL_WIDTH - 1;

    localparam BANK_LSB    = COL_MSB + 1;
    localparam BANK_MSB    = BANK_LSB + BANK_WIDTH - 1;

    localparam ROW_LSB     = BANK_MSB + 1;
    localparam ROW_MSB     = ROW_LSB + ROW_WIDTH - 1;

    localparam RANK_LSB    = ROW_MSB + 1;
    localparam RANK_MSB    = RANK_LSB + RANK_WIDTH - 1;

    localparam DIMM_LSB    = RANK_MSB + 1;
    localparam DIMM_MSB    = DIMM_LSB + DIMM_WIDTH - 1;

    localparam CHAN_LSB    = DIMM_MSB + 1;
    localparam CHAN_MSB    = CHAN_LSB + CHANNEL_WIDTH - 1;

    always_comb begin
        col     = addr[COL_MSB:COL_LSB];
        bank    = addr[BANK_MSB:BANK_LSB];
        row     = addr[ROW_MSB:ROW_LSB];
        rank    = addr[RANK_MSB:RANK_LSB];
        dimm    = addr[DIMM_MSB:DIMM_LSB];
        channel = addr[CHAN_MSB:CHAN_LSB];
    end

endmodule
