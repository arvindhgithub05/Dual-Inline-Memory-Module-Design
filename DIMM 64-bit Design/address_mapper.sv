module address_mapper #(
    parameter CHANNEL_BITS = 1,
    parameter DIMM_BITS    = 1,
    parameter RANK_BITS    = 1,
    parameter BANK_BITS    = 3,
    parameter ROW_BITS     = 14,
    parameter COL_BITS     = 10,

    // Total width automatically calculated
    parameter ADDR_WIDTH = CHANNEL_BITS + DIMM_BITS + RANK_BITS +
                           BANK_BITS + ROW_BITS + COL_BITS
)(
    input  logic [ADDR_WIDTH-1:0] address,

    output logic [CHANNEL_BITS-1:0] channel,
    output logic [DIMM_BITS-1:0]    dimm,
    output logic [RANK_BITS-1:0]    rank,
    output logic [BANK_BITS-1:0]    bank,
    output logic [ROW_BITS-1:0]     row,
    output logic [COL_BITS-1:0]     column
);

    // Start LSB = 0, build upward
    localparam COL_LSB    = 0;
    localparam ROW_LSB    = COL_LSB  + COL_BITS;
    localparam BANK_LSB   = ROW_LSB  + ROW_BITS;
    localparam RANK_LSB   = BANK_LSB + BANK_BITS;
    localparam DIMM_LSB   = RANK_LSB + RANK_BITS;
    localparam CHAN_LSB   = DIMM_LSB + DIMM_BITS;

    // Slice fields
    assign column  = address[COL_LSB  +: COL_BITS];
    assign row     = address[ROW_LSB  +: ROW_BITS];
    assign bank    = address[BANK_LSB +: BANK_BITS];
    assign rank    = address[RANK_LSB +: RANK_BITS];
    assign dimm    = address[DIMM_LSB +: DIMM_BITS];
    assign channel = address[CHAN_LSB +: CHANNEL_BITS];

endmodule
