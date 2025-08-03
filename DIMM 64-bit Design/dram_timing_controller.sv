module dram_timing_controller #(
    parameter NUM_CHANNELS = 2,
    parameter NUM_RANKS = 2,
    parameter NUM_BANKS = 8,
    parameter tRCD = 4,   // ACT to READ/WRITE
    parameter tRP  = 4,   // PRE to ACT
    parameter tRAS = 8,   // ACT to PRE
    parameter tRFC = 10,  // REFRESH cycle time
    parameter tWR  = 3,   // WRITE to PRE
    parameter tCCD = 2    // READ/WRITE to next READ/WRITE
)(
    input logic clk,
    input logic reset,

    input logic cmd_valid,
    input logic [2:0] cmd_type, // 0=ACT, 1=READ, 2=WRITE, 3=PRE, 4=REFRESH
    input logic [$clog2(NUM_CHANNELS)-1:0] chan_id,
    input logic [$clog2(NUM_RANKS)-1:0] rank_id,
    input logic [$clog2(NUM_BANKS)-1:0] bank_id,
    input logic [31:0] current_time,

    output logic timing_ok,
    output logic [3:0] stall_cycles
);

    typedef enum logic [2:0] {
        CMD_ACT    = 3'd0,
        CMD_READ   = 3'd1,
        CMD_WRITE  = 3'd2,
        CMD_PRE    = 3'd3,
        CMD_REF    = 3'd4
    } cmd_t;

    // Track last operation times per bank
    logic [31:0] last_act_time   [NUM_CHANNELS][NUM_RANKS][NUM_BANKS];
    logic [31:0] last_read_time  [NUM_CHANNELS][NUM_RANKS][NUM_BANKS];
    logic [31:0] last_write_time [NUM_CHANNELS][NUM_RANKS][NUM_BANKS];
    logic [31:0] last_pre_time   [NUM_CHANNELS][NUM_RANKS][NUM_BANKS];
    logic [31:0] last_refresh_time [NUM_CHANNELS][NUM_RANKS];

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            for (int c = 0; c < NUM_CHANNELS; c++)
            for (int r = 0; r < NUM_RANKS; r++) begin
                last_refresh_time[c][r] <= 0;
                for (int b = 0; b < NUM_BANKS; b++) begin
                    last_act_time[c][r][b]   <= 0;
                    last_read_time[c][r][b]  <= 0;
                    last_write_time[c][r][b] <= 0;
                    last_pre_time[c][r][b]   <= 0;
                end
            end
        end else if (cmd_valid) begin
            case (cmd_type)
                CMD_ACT: begin
                    if (current_time >= last_pre_time[chan_id][rank_id][bank_id] + tRP) begin
                        last_act_time[chan_id][rank_id][bank_id] <= current_time;
                        timing_ok <= 1;
                        stall_cycles <= 0;
                    end else begin
                        timing_ok <= 0;
                        stall_cycles <= (last_pre_time[chan_id][rank_id][bank_id] + tRP) - current_time;
                    end
                end

                CMD_READ: begin
                    if (current_time >= last_act_time[chan_id][rank_id][bank_id] + tRCD &&
                        current_time >= last_read_time[chan_id][rank_id][bank_id] + tCCD) begin
                        last_read_time[chan_id][rank_id][bank_id] <= current_time;
                        timing_ok <= 1;
                        stall_cycles <= 0;
                    end else begin
                        timing_ok <= 0;
                        stall_cycles <= $max(
                            (last_act_time[chan_id][rank_id][bank_id] + tRCD) - current_time,
                            (last_read_time[chan_id][rank_id][bank_id] + tCCD) - current_time
                        );
                    end
                end

                CMD_WRITE: begin
                    if (current_time >= last_act_time[chan_id][rank_id][bank_id] + tRCD &&
                        current_time >= last_write_time[chan_id][rank_id][bank_id] + tCCD) begin
                        last_write_time[chan_id][rank_id][bank_id] <= current_time;
                        timing_ok <= 1;
                        stall_cycles <= 0;
                    end else begin
                        timing_ok <= 0;
                        stall_cycles <= $max(
                            (last_act_time[chan_id][rank_id][bank_id] + tRCD) - current_time,
                            (last_write_time[chan_id][rank_id][bank_id] + tCCD) - current_time
                        );
                    end
                end

                CMD_PRE: begin
                    if (current_time >= last_act_time[chan_id][rank_id][bank_id] + tRAS &&
                        current_time >= last_write_time[chan_id][rank_id][bank_id] + tWR) begin
                        last_pre_time[chan_id][rank_id][bank_id] <= current_time;
                        timing_ok <= 1;
                        stall_cycles <= 0;
                    end else begin
                        timing_ok <= 0;
                        stall_cycles <= $max(
                            (last_act_time[chan_id][rank_id][bank_id] + tRAS) - current_time,
                            (last_write_time[chan_id][rank_id][bank_id] + tWR) - current_time
                        );
                    end
                end

                CMD_REF: begin
                    if (current_time >= last_refresh_time[chan_id][rank_id] + tRFC) begin
                        last_refresh_time[chan_id][rank_id] <= current_time;
                        timing_ok <= 1;
                        stall_cycles <= 0;
                    end else begin
                        timing_ok <= 0;
                        stall_cycles <= (last_refresh_time[chan_id][rank_id] + tRFC) - current_time;
                    end
                end
            endcase
        end else begin
            timing_ok <= 0;
            stall_cycles <= 0;
        end
    end

endmodule
