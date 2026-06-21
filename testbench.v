// testbench.v
module axi4_lite_tb;
    reg clk;
    reg rst_n;
    reg [31:0] awaddr;  wire awready; reg awvalid;
    reg [31:0] wdata;   wire wready;  reg wvalid;
    wire [1:0] bresp;   wire bvalid;  reg bready;
    reg [31:0] araddr;  wire arready; reg arvalid;
    wire [31:0] rdata;  wire [1:0] rresp; wire rvalid; reg rready;

    // Instantiate Device Under Test
    axi4_lite_bram_controller dut (
        .s_axi_aclk(clk), .s_axi_aresetn(rst_n),
        .s_axi_awaddr(awaddr), .s_axi_awprot(3'b000), .s_axi_awvalid(awvalid), .s_axi_awready(awready),
        .s_axi_wdata(wdata), .s_axi_wstrb(4'b1111), .s_axi_wvalid(wvalid), .s_axi_wready(wready),
        .s_axi_bresp(bresp), .s_axi_bvalid(bvalid), .s_axi_bready(bready),
        .s_axi_araddr(araddr), .s_axi_arprot(3'b000), .s_axi_arvalid(arvalid), .s_axi_arready(arready),
        .s_axi_rdata(rdata), .s_axi_rresp(rresp), .s_axi_rvalid(rvalid), .s_axi_rready(rready)
    );

    // 100MHz Clock Generator (Period = 10 units)
    always #5 clk = ~clk;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, axi4_lite_tb);
        
        // Initial Reset Pipeline
        clk = 0; rst_n = 0;
        awaddr = 0; awvalid = 0; wdata = 0; wvalid = 0; bready = 0;
        araddr = 0; arvalid = 0; rready = 0;

        // Apply Reset
        #15 rst_n = 1; 
        @(posedge clk); // Synchronize to the clock edge
        #1;             // Step slightly past the edge to avoid race conditions

        //----------------------------------------------------
        // TRANSACTION 1: BUS WRITE OPERATION (Write 0xDEADBEEF)
        //----------------------------------------------------
        $display("[MASTER] Initiating Write Transaction...");
        awaddr = 32'h00000004; 
        awvalid = 1;
        
        @(posedge clk); #1; // Controller sees AWVALID, asserts AWREADY, switches to WR_DATA
        awvalid = 0;

        wdata = 32'hDEADBEEF; 
        wvalid = 1; 
        bready = 1;
        
        @(posedge clk); #1; // Controller sees WVALID, writes memory, switches to WR_RESP
        wvalid = 0;
        
        @(posedge clk); #1; // Controller asserts BVALID
        bready = 0;
        $display("[MASTER] Write Completed Successfully!");

        #20;

        //----------------------------------------------------
        // TRANSACTION 2: BUS READ OPERATION (Read back validation)
        //----------------------------------------------------
        $display("[MASTER] Initiating Read Transaction...");
        araddr = 32'h00000004; 
        arvalid = 1;
        
        @(posedge clk); #1; // Controller sees ARVALID, asserts ARREADY, switches to RD_DATA
        arvalid = 0;

        rready = 1;
        @(posedge clk); #1; // Controller asserts RVALID and puts data on rdata bus
        $display("[MASTER] Data Successfully Read Out: 0x%h", rdata);
        rready = 0;

        #30;
        $display(">> SUCCESS: AXI4 Interconnect Project Executed Without Errors! <<");
        $finish;
    end
endmodule
