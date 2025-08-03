// command_encoder.sv
// Encodes high-level DRAM commands into RAS/CAS/WE signals

module command_encoder #(
    parameter CMD_WIDTH = 3
)(
    input  logic        clk,
    input  logic        rst_n,
    input  logic [CMD_WIDTH-1:0] command,      // Encoded command input
    input  logic        addr_valid,            // Address valid signal
    input  logic [2:0]  bank_addr,             // Bank address (optional use)
    input  logic [1:0]  rank_addr,             // Rank address (optional use)
    input  logic        chip_select,           // DIMM level chip select

    output logic        RAS_n,
    output logic        CAS_n,
    output logic        WE_n,
    output logic        cmd_valid,
    output logic [CMD_WIDTH-1:0] decoded_cmd   // For debugging
);

    // Define command enums
    typedef enum logic [CMD_WIDTH-1:0] {
        CMD_NOP      = 3'b000,
        CMD_ACTIVATE = 3'b001,
        CMD_READ     = 3'b010,
        CMD_WRITE    = 3'b011,
        CMD_PRECHARGE= 3'b100,
        CMD_REFRESH  = 3'b101
    } command_t;

    command_t current_cmd;

    // Drive outputs
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            RAS_n      <= 1'b1;
            CAS_n      <= 1'b1;
            WE_n       <= 1'b1;
            cmd_valid  <= 1'b0;
            decoded_cmd<= CMD_NOP;
        end else if (addr_valid && chip_select) begin
            current_cmd <= command;
            decoded_cmd <= command;
            cmd_valid   <= 1'b1;

            unique case (command)
                CMD_NOP: begin
                    RAS_n <= 1;
                    CAS_n <= 1;
                    WE_n  <= 1;
                end
                CMD_ACTIVATE: begin
                    RAS_n <= 0;
                    CAS_n <= 1;
                    WE_n  <= 1;
                end
                CMD_READ: begin
                    RAS_n <= 1;
                    CAS_n <= 0;
                    WE_n  <= 1;
                end
                CMD_WRITE: begin
                    RAS_n <= 1;
                    CAS_n <= 0;
                    WE_n  <= 0;
                end
                CMD_PRECHARGE: begin
                    RAS_n <= 0;
                    CAS_n <= 1;
                    WE_n  <= 0;
                end
                CMD_REFRESH: begin
                    RAS_n <= 0;
                    CAS_n <= 0;
                    WE_n  <= 1;
                end
                default: begin
                    RAS_n <= 1;
                    CAS_n <= 1;
                    WE_n  <= 1;
                end
            endcase
        end else begin
            // No valid command
            RAS_n     <= 1;
            CAS_n     <= 1;
            WE_n      <= 1;
            cmd_valid <= 0;
        end
    end

endmodule
