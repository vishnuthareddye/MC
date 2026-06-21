// axi4_lite_bram_controller.v
// AXI4-Lite to Block RAM Controller

module axi4_lite_bram_controller (
    // Clock and Reset
    input wire s_axi_aclk,
    input wire s_axi_aresetn,
    
    // AXI4-Lite Write Address Channel
    input wire [31:0] s_axi_awaddr,
    input wire [2:0] s_axi_awprot,
    input wire s_axi_awvalid,
    output reg s_axi_awready,
    
    // AXI4-Lite Write Data Channel
    input wire [31:0] s_axi_wdata,
    input wire [3:0] s_axi_wstrb,
    input wire s_axi_wvalid,
    output reg s_axi_wready,
    
    // AXI4-Lite Write Response Channel
    output reg [1:0] s_axi_bresp,
    output reg s_axi_bvalid,
    input wire s_axi_bready,
    
    // AXI4-Lite Read Address Channel
    input wire [31:0] s_axi_araddr,
    input wire [2:0] s_axi_arprot,
    input wire s_axi_arvalid,
    output reg s_axi_arready,
    
    // AXI4-Lite Read Data Channel
    output reg [31:0] s_axi_rdata,
    output reg [1:0] s_axi_rresp,
    output reg s_axi_rvalid,
    input wire s_axi_rready
);

    // FSM States
    localparam IDLE = 3'b000;
    localparam WR_ADDR = 3'b001;
    localparam WR_DATA = 3'b010;
    localparam WR_RESP = 3'b011;
    localparam RD_ADDR = 3'b100;
    localparam RD_DATA = 3'b101;

    // Internal Registers
    reg [2:0] state, next_state;
    reg [31:0] bram [0:255];  // 256 x 32-bit Block RAM
    reg [31:0] addr_reg;
    reg [31:0] data_reg;

    // FSM Logic
    always @(posedge s_axi_aclk) begin
        if (!s_axi_aresetn)
            state <= IDLE;
        else
            state <= next_state;
    end

    always @(*) begin
        next_state = state;
        s_axi_awready = 0;
        s_axi_wready = 0;
        s_axi_bvalid = 0;
        s_axi_arready = 0;
        s_axi_rvalid = 0;
        s_axi_bresp = 2'b00;  // OKAY response
        s_axi_rresp = 2'b00;  // OKAY response

        case (state)
            IDLE: begin
                if (s_axi_awvalid) begin
                    s_axi_awready = 1;
                    next_state = WR_DATA;
                end else if (s_axi_arvalid) begin
                    s_axi_arready = 1;
                    next_state = RD_DATA;
                end
            end

            WR_DATA: begin
                if (s_axi_wvalid) begin
                    s_axi_wready = 1;
                    next_state = WR_RESP;
                end
            end

            WR_RESP: begin
                s_axi_bvalid = 1;
                if (s_axi_bready) begin
                    next_state = IDLE;
                end
            end

            RD_DATA: begin
                s_axi_rvalid = 1;
                if (s_axi_rready) begin
                    next_state = IDLE;
                end
            end

            default: next_state = IDLE;
        endcase
    end

    // Write Logic
    always @(posedge s_axi_aclk) begin
        if (!s_axi_aresetn) begin
            addr_reg <= 0;
            data_reg <= 0;
        end else begin
            // Capture write address
            if (s_axi_awvalid && s_axi_awready)
                addr_reg <= s_axi_awaddr;

            // Capture write data and perform write
            if (s_axi_wvalid && s_axi_wready) begin
                data_reg <= s_axi_wdata;
                bram[addr_reg[9:2]] <= s_axi_wdata;  // Write to BRAM
            end
        end
    end

    // Read Logic
    always @(posedge s_axi_aclk) begin
        if (!s_axi_aresetn) begin
            s_axi_rdata <= 0;
        end else begin
            // Capture read address and perform read
            if (s_axi_arvalid && s_axi_arready) begin
                s_axi_rdata <= bram[s_axi_araddr[9:2]];  // Read from BRAM
            end
        end
    end

endmodule
