module burst_controller #(
    parameter BURST_LENGTH = 8,
    parameter COL_ADDR_WIDTH = 10
)(
    input  logic clk,
    input  logic reset,
    input  logic start_burst,                         // Initiates a new burst
    input  logic read_not_write,                      // 1 = read, 0 = write
    input  logic [COL_ADDR_WIDTH-1:0] col_start_addr, // Starting column address

    output logic [COL_ADDR_WIDTH-1:0] current_col_addr, // Column address per beat
    output logic data_enable,                          // High during data beat
    output logic burst_done                            // High when burst ends
);

    logic [$clog2(BURST_LENGTH)-1:0] burst_counter;
    logic active_burst;

    // Burst logic
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            burst_counter     <= 0;
            active_burst      <= 0;
            burst_done        <= 0;
        end else begin
            if (start_burst) begin
                active_burst  <= 1;
                burst_counter <= 0;
                burst_done    <= 0;
            end else if (active_burst) begin
                burst_counter <= burst_counter + 1;

                if (burst_counter == BURST_LENGTH - 1) begin
                    active_burst <= 0;
                    burst_done   <= 1;
                end else begin
                    burst_done   <= 0;
                end
            end else begin
                burst_done <= 0;
            end
        end
    end

    // Column address generation
    assign current_col_addr = col_start_addr + burst_counter;

    // Enable during active burst
    assign data_enable = active_burst;

endmodule
