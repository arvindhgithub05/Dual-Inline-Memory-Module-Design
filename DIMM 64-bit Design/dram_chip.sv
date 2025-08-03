/*
Models:
8 banks
Per-bank row buffer
Reads and writes via proper RAS/CAS/WE logic
Bidirectional 8-bit data bus with tri-stating
*/

module dram_chip (
    input  logic        clk,
    input  logic        rst_n,

    // Control Signals (Active Low)
    input  logic        CS_n,
    input  logic        RAS_n,
    input  logic        CAS_n,
    input  logic        WE_n,

    // Address Inputs
    input  logic [2:0]  bank_addr,   // 3-bit bank select
    input  logic [2:0]  row_addr,    // 3-bit row select (0-7)
    input  logic [2:0]  col_addr,    // 3-bit column select (0-7)

    // Data I/O
    inout  logic [7:0]  data_bus,    // Bidirectional data bus (8 bits)

    // Read/Write Enable (external controller sets direction)
    input  logic        read_enable,
    input  logic        write_enable
);

    // DRAM Memory Array
    logic [7:0][7:0][7:0][7:0] mem;  // mem[bank][array][row][col]

    // Row buffer per bank to store activated row address
    logic [2:0] row_buffer[7:0];  // One 3-bit row address per bank

    // Internal data register to drive data bus during read
    logic [7:0] read_data;

    // Internal write data bus
    wire [7:0] write_data = data_bus;

    // Tri-state data bus logic
    assign data_bus = (read_enable && !CS_n && !RAS_n && !CAS_n && WE_n) ? read_data : 8'bz;

    // ACTIVATE Command (RAS_n = 0, CAS_n = 1, WE_n = 1)
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            row_buffer <= '{default: 3'b000};
        end else if (!CS_n && !RAS_n && CAS_n && WE_n) begin
            // Latch the row address into the row buffer for selected bank
            row_buffer[bank_addr] <= row_addr;
        end
    end

    // READ Command (RAS_n = 1, CAS_n = 0, WE_n = 1)
    always_ff @(posedge clk) begin
        if (!CS_n && RAS_n && !CAS_n && WE_n && read_enable) begin
            for (int i = 0; i < 8; i++) begin
                read_data[i] <= mem[bank_addr][i][row_buffer[bank_addr]][col_addr];
            end
        end
    end

    // WRITE Command (RAS_n = 1, CAS_n = 0, WE_n = 0)
    always_ff @(posedge clk) begin
        if (!CS_n && RAS_n && !CAS_n && !WE_n && write_enable) begin
            for (int i = 0; i < 8; i++) begin
                mem[bank_addr][i][row_buffer[bank_addr]][col_addr] <= write_data[i];
            end
        end
    end

endmodule
