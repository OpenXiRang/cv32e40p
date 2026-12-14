`timescale 1ns/1ps
module tb_rtos;
  logic clk = 0; always #5 clk = ~clk;
  logic rst_n = 1;

  logic        instr_req_o, instr_gnt_i, instr_rvalid_i = 0;
  logic [31:0] instr_addr_o, instr_rdata_i = 32'h0000_0013;

  logic        data_req_o, data_gnt_i, data_rvalid_i = 0, data_we_o;
  logic [3:0]  data_be_o;
  logic [31:0] data_addr_o, data_wdata_o, data_rdata_i = 32'd0;

  reg [31:0] ram [0:16383];
  reg [63:0] mtime = 64'd0;
  reg [63:0] mtimecmp = 64'hFFFF_FFFF_FFFF_FFFF;
  wire irq_timer = (mtime >= mtimecmp);

  assign instr_gnt_i = instr_req_o;
  assign data_gnt_i  = data_req_o;

  cv32e40p_top #(
    .COREV_PULP(0), .COREV_CLUSTER(0), .FPU(0), .ZFINX(0), .NUM_MHPMCOUNTERS(1)
  ) dut (
    .clk_i(clk), .rst_ni(rst_n),
    .pulp_clock_en_i(1'b0), .scan_cg_en_i(1'b0),
    .boot_addr_i(32'h0000_0080), .mtvec_addr_i(32'h0000_0000),
    .dm_halt_addr_i(32'h1A11_0800), .hart_id_i(32'd0),
    .dm_exception_addr_i(32'h1A11_0808),
    .instr_req_o(instr_req_o), .instr_gnt_i(instr_gnt_i),
    .instr_rvalid_i(instr_rvalid_i), .instr_addr_o(instr_addr_o),
    .instr_rdata_i(instr_rdata_i),
    .data_req_o(data_req_o), .data_gnt_i(data_gnt_i),
    .data_rvalid_i(data_rvalid_i), .data_we_o(data_we_o),
    .data_be_o(data_be_o), .data_addr_o(data_addr_o),
    .data_wdata_o(data_wdata_o), .data_rdata_i(data_rdata_i),
    .irq_i({24'd0, irq_timer, 7'd0}), .irq_ack_o(), .irq_id_o(),
    .debug_req_i(1'b0), .debug_havereset_o(), .debug_running_o(), .debug_halted_o(),
    .fetch_enable_i(1'b1), .core_sleep_o()
  );

  initial begin
    for (int i = 0; i < 16384; i++) ram[i] = 32'd0;
    $readmemh("rtos.hex", ram);
  end

  always @(posedge clk) begin
    if (rst_n) mtime <= mtime + 64'd1;
    instr_rvalid_i <= instr_req_o;
    if (instr_req_o) instr_rdata_i <= ram[instr_addr_o[15:2]];

    data_rvalid_i <= data_req_o;
    if (data_req_o) begin
      if (data_we_o) begin
        if (data_addr_o == 32'h1000_0000) begin
          $write("%c", data_wdata_o[7:0]);
          $fflush();
        end else if (data_addr_o == 32'h1000_0004) begin
          $finish;
        end else if (data_addr_o == 32'h0200_4000) begin
          mtimecmp[31:0] <= data_wdata_o;
        end else if (data_addr_o == 32'h0200_4004) begin
          mtimecmp[63:32] <= data_wdata_o;
        end else if (data_addr_o[31:16] == 16'h0000) begin
          logic [31:0] cur;
          cur = ram[data_addr_o[15:2]];
          if (data_be_o[0]) cur[7:0]   = data_wdata_o[7:0];
          if (data_be_o[1]) cur[15:8]  = data_wdata_o[15:8];
          if (data_be_o[2]) cur[23:16] = data_wdata_o[23:16];
          if (data_be_o[3]) cur[31:24] = data_wdata_o[31:24];
          ram[data_addr_o[15:2]] <= cur;
        end
      end else begin
        if (data_addr_o == 32'h0200_BFF8)      data_rdata_i <= mtime[31:0];
        else if (data_addr_o == 32'h0200_BFFC) data_rdata_i <= mtime[63:32];
        else if (data_addr_o == 32'h0200_4000) data_rdata_i <= mtimecmp[31:0];
        else if (data_addr_o == 32'h0200_4004) data_rdata_i <= mtimecmp[63:32];
        else if (data_addr_o[31:16] == 16'h0000) data_rdata_i <= ram[data_addr_o[15:2]];
        else data_rdata_i <= 32'd0;
      end
    end
  end

  initial begin
    #1; rst_n = 0;
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (250000) @(posedge clk);
    $fatal(1, "CV32E40P_RTOS_TIMEOUT");
  end
endmodule
