# AXI4-Lite BRAM Controller

A Verilog implementation of an AXI4-Lite slave interface connected to a Block RAM (BRAM) controller.

## Overview

This project implements a complete AXI4-Lite interconnect with the following components:

- **Controller Module** (`axi4_lite_bram_controller.v`): Manages AXI4-Lite protocol transactions and BRAM access
- **Testbench** (`testbench.v`): Comprehensive test suite that validates read/write operations

## Features

✅ Full AXI4-Lite slave interface compliance  
✅ 256 x 32-bit Block RAM storage  
✅ Write and Read transaction support  
✅ Proper handshaking protocol (VALID/READY signals)  
✅ Finite State Machine (FSM) based control  
✅ Clock and reset synchronization  

## Project Structure

```
mc/
├── axi4_lite_bram_controller.v    # Main controller module
├── testbench.v                     # Testbench with test scenarios
└── README.md                       # This file
```

## How It Works

### Write Transaction Flow
1. Master asserts `s_axi_awvalid` with write address
2. Controller responds with `s_axi_awready`
3. Master provides write data with `s_axi_wvalid`
4. Controller acknowledges with `s_axi_wready` and writes to BRAM
5. Controller asserts `s_axi_bvalid` with write response
6. Master acknowledges with `s_axi_bready`

### Read Transaction Flow
1. Master asserts `s_axi_arvalid` with read address
2. Controller responds with `s_axi_arready`
3. Controller reads from BRAM and asserts `s_axi_rvalid` with data
4. Master acknowledges with `s_axi_rready`

## Running the Testbench

### Using Vivado Simulator (Recommended)
```bash
vivado -mode batch -source simulate.tcl
```

### Using Icarus Verilog
```bash
iverilog -o sim axi4_lite_bram_controller.v testbench.v
vvp sim
```

### Using ModelSim
```bash
vlog axi4_lite_bram_controller.v testbench.v
vsim -c axi4_lite_tb -do "run -all"
```

## Test Scenarios

The testbench includes:

1. **Write Transaction**: Writes `0xDEADBEEF` to address `0x00000004`
2. **Read Transaction**: Reads back the written value from the same address
3. **Verification**: Confirms data integrity after write-read cycle

## Specifications

| Parameter | Value |
|-----------|-------|
| Clock Frequency | 100 MHz |
| Data Width | 32 bits |
| Address Width | 32 bits |
| BRAM Depth | 256 entries |
| Protocol | AXI4-Lite |

## Signals

### Global Signals
- `s_axi_aclk`: Clock input
- `s_axi_aresetn`: Active-low reset

### Write Address Channel
- `s_axi_awaddr[31:0]`: Write address
- `s_axi_awvalid`: Address valid
- `s_axi_awready`: Address ready
- `s_axi_awprot[2:0]`: Protection type

### Write Data Channel
- `s_axi_wdata[31:0]`: Write data
- `s_axi_wvalid`: Data valid
- `s_axi_wready`: Data ready
- `s_axi_wstrb[3:0]`: Write strobes (byte enables)

### Write Response Channel
- `s_axi_bresp[1:0]`: Write response (00 = OKAY)
- `s_axi_bvalid`: Response valid
- `s_axi_bready`: Response ready

### Read Address Channel
- `s_axi_araddr[31:0]`: Read address
- `s_axi_arvalid`: Address valid
- `s_axi_arready`: Address ready
- `s_axi_arprot[2:0]`: Protection type

### Read Data Channel
- `s_axi_rdata[31:0]`: Read data
- `s_axi_rvalid`: Data valid
- `s_axi_rready`: Data ready
- `s_axi_rresp[1:0]`: Read response (00 = OKAY)

## Expected Output

```
[MASTER] Initiating Write Transaction...
[MASTER] Write Completed Successfully!
[MASTER] Initiating Read Transaction...
[MASTER] Data Successfully Read Out: 0xdeadbeef
>> SUCCESS: AXI4 Interconnect Project Executed Without Errors! <<
```

## Future Enhancements

- [ ] Add burst transaction support (AXLEN, AXSIZE)
- [ ] Implement protection/security levels
- [ ] Add error injection for testing robustness
- [ ] Create SystemVerilog UVM testbench
- [ ] Add performance metrics (latency, throughput)

## References

- [ARM AXI4-Lite Protocol Specification](https://developer.arm.com/documentation/ihi0022/h/)
- [Xilinx AXI Protocol Documentation](https://www.xilinx.com/wpc/xilinx_wp426_axi.pdf)

## License

This project is open-source and available for educational and commercial use.

## Author

Created by: vishnuthareddye  
Date: June 2026

---

**Questions or Issues?** Feel free to open an issue or start a discussion in this repository!
