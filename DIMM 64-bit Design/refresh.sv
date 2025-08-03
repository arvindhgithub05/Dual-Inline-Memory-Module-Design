// refresh.sv
// Generates a periodic refresh request pulse every tREFI (refresh interval) cycles

module refresh #(
    parameter TREFI_CYCLES = 7800  // For example, 7.8 µs @ 1MHz = 7800 cycles
)(
    input  logic clk,
    input  logic rst_n,
    input  logic enable,         // Enable refresh mechanism

    output logic refresh_req     // 1-cycle high pulse
);

    logic [$clog2(TREFI_CYCLES):0] counter;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            counter      <= '0;
            refresh_req  <= 0;
        end else if (enable) begin
            if (counter == TREFI_CYCLES - 1) begin
                refresh_req <= 1;
                counter     <= 0;
            end else begin
                refresh_req <= 0;
                counter     <= counter + 1;
            end
        end else begin
            // If refresh disabled, hold everything
            refresh_req <= 0;
            counter     <= 0;
        end
    end

endmodule
