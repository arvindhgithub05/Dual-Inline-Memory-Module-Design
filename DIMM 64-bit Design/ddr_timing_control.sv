// Enforces DDR timing rules for each bank independently

module ddr_timing_control #(
    parameter BANKS        = 8,
    parameter TIMER_WIDTH  = 8,  // Enough to count up to largest tXXX
    parameter tRCD         = 4,
    parameter tRP          = 4,
    parameter tRAS         = 10,
    parameter tRC          = 14,
    parameter tBURST       = 4,
    parameter tCCD         = 4,
    parameter tWTR         = 4
)(
    input  logic clk,
    input  logic rst,

    input  logic [2:0] bank_id,        // From scheduler
    input  logic       activate_req,   // ACTIVATE command issued
    input  logic       read_req,       // READ command issued
    input  logic       write_req,      // WRITE command issued
    input  logic       precharge_req,  // PRECHARGE command issued

    output logic       activate_ok,
    output logic       read_ok,
    output logic       write_ok,
    output logic       precharge_ok
);

    typedef struct packed {
        logic        row_open;
        logic [TIMER_WIDTH-1:0] timer_ras;
        logic [TIMER_WIDTH-1:0] timer_rcd;
        logic [TIMER_WIDTH-1:0] timer_burst;
        logic [TIMER_WIDTH-1:0] timer_ccd;
        logic [TIMER_WIDTH-1:0] timer_wtr;
    } bank_state_t;

    bank_state_t bank[BANKS];

    // Reset logic
    integer i;
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < BANKS; i++) begin
                bank[i].row_open <= 0;
                bank[i].timer_ras <= 0;
                bank[i].timer_rcd <= 0;
                bank[i].timer_burst <= 0;
                bank[i].timer_ccd <= 0;
                bank[i].timer_wtr <= 0;
            end
        end else begin
            // Decrement all active timers
            for (i = 0; i < BANKS; i++) begin
                if (bank[i].timer_ras > 0)    bank[i].timer_ras--;
                if (bank[i].timer_rcd > 0)    bank[i].timer_rcd--;
                if (bank[i].timer_burst > 0)  bank[i].timer_burst--;
                if (bank[i].timer_ccd > 0)    bank[i].timer_ccd--;
                if (bank[i].timer_wtr > 0)    bank[i].timer_wtr--;
            end

            // Activation
            if (activate_req && !bank[bank_id].row_open && bank[bank_id].timer_ras == 0) begin
                bank[bank_id].row_open    <= 1;
                bank[bank_id].timer_rcd   <= tRCD;
                bank[bank_id].timer_ras   <= tRAS;
            end

            // Read
            if (read_req && bank[bank_id].row_open && bank[bank_id].timer_rcd == 0) begin
                bank[bank_id].timer_burst <= tBURST;
                bank[bank_id].timer_ccd   <= tCCD;
            end

            // Write
            if (write_req && bank[bank_id].row_open && bank[bank_id].timer_rcd == 0) begin
                bank[bank_id].timer_burst <= tBURST;
                bank[bank_id].timer_wtr   <= tWTR;
            end

            // Precharge
            if (precharge_req && bank[bank_id].row_open && bank[bank_id].timer_ras == 0) begin
                bank[bank_id].row_open    <= 0;
            end
        end
    end

    // Grant logic
    assign activate_ok   = !bank[bank_id].row_open && bank[bank_id].timer_ras == 0;
    assign read_ok       = bank[bank_id].row_open && bank[bank_id].timer_rcd == 0 && bank[bank_id].timer_wtr == 0;
    assign write_ok      = bank[bank_id].row_open && bank[bank_id].timer_rcd == 0 && bank[bank_id].timer_ccd == 0;
    assign precharge_ok  = bank[bank_id].row_open && bank[bank_id].timer_ras == 0;

endmodule
