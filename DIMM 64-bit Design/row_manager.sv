// row_manager.sv
// Tracks row status per bank and determines row hit/miss/closed status.

module row_manager #(
    parameter BANKS       = 8,     // Number of banks per chip
    parameter ROW_ADDR_W  = 14     // Width of row address
)(
    input  logic                    clk,
    input  logic                    rst,

    // Request interface
    input  logic                    req_valid,
    input  logic [$clog2(BANKS)-1:0] bank_id,
    input  logic [ROW_ADDR_W-1:0]    row_addr,

    // Status update interface from scheduler/timing ctrl
    input  logic                    precharge_issued,
    input  logic                    activate_issued,

    // For ACTIVATE: provide which bank and which row was activated
    input  logic [$clog2(BANKS)-1:0] act_bank_id,
    input  logic [ROW_ADDR_W-1:0]    act_row_addr,

    // For PRECHARGE: which bank to close
    input  logic [$clog2(BANKS)-1:0] pre_bank_id,

    // Output: Row status
    output logic                    row_hit,
    output logic                    row_miss,
    output logic                    row_closed
);

    // Internal row tracking per bank
    logic [ROW_ADDR_W-1:0] open_row [BANKS-1:0];
    logic                 row_open [BANKS-1:0];

    // Default output logic
    always_comb begin
        row_hit    = 1'b0;
        row_miss   = 1'b0;
        row_closed = 1'b0;

        if (req_valid) begin
            if (row_open[bank_id]) begin
                if (open_row[bank_id] == row_addr) begin
                    row_hit = 1'b1;    // ✅ Row is already open and matches
                end else begin
                    row_miss = 1'b1;   // ❌ Different row is open
                end
            end else begin
                row_closed = 1'b1;     // 🚫 No row currently open
            end
        end
    end

    // Update open row status
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            for (int i = 0; i < BANKS; i++) begin
                row_open[i] <= 1'b0;
                open_row[i] <= '0;
            end
        end else begin
            // Handle precharge → close the bank
            if (precharge_issued) begin
                row_open[pre_bank_id] <= 1'b0;
            end

            // Handle activate → open a row in the bank
            if (activate_issued) begin
                row_open[act_bank_id] <= 1'b1;
                open_row[act_bank_id] <= act_row_addr;
            end
        end
    end

endmodule
