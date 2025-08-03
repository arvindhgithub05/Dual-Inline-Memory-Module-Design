// scheduler.sv
// Prioritizes refresh > read > write, triggers commands one at a time

module scheduler (
    input  logic        clk,
    input  logic        rst_n,
    
    input  logic        refresh_req,  // From refresh logic

    input  logic        cmd_valid,    // External command request
    input  logic [1:0]  cmd_type,     // 00=READ, 01=WRITE, 10=REFRESH
    input  logic        cmd_done,     // One-shot ack from controller

    output logic        do_refresh,
    output logic        do_read,
    output logic        do_write
);

    typedef enum logic [1:0] {
        IDLE     = 2'b00,
        REFRESH  = 2'b01,
        READ     = 2'b10,
        WRITE    = 2'b11
    } state_t;

    state_t current_state, next_state;

    // Priority FSM logic
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            current_state <= IDLE;
        else
            current_state <= next_state;
    end

    always_comb begin
        // Default all triggers to 0
        do_refresh = 0;
        do_read    = 0;
        do_write   = 0;
        next_state = current_state;

        case (current_state)
            IDLE: begin
                if (refresh_req) begin
                    do_refresh = 1;
                    next_state = REFRESH;
                end else if (cmd_valid) begin
                    case (cmd_type)
                        2'b00: begin do_read = 1;  next_state = READ;   end
                        2'b01: begin do_write = 1; next_state = WRITE;  end
                        default: next_state = IDLE;
                    endcase
                end
            end

            REFRESH: if (cmd_done) next_state = IDLE;
            READ:    if (cmd_done) next_state = IDLE;
            WRITE:   if (cmd_done) next_state = IDLE;

            default: next_state = IDLE;
        endcase
    end

endmodule
