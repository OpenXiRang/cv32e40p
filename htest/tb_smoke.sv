`timescale 1ns/1ps
module tb_cv32e40p;
  logic clk = 0; always #5 clk = ~clk;
  logic rst_n = 0;

  logic        instr_req_o, instr_gnt_i = 1, instr_rvalid_i = 0;
  logic [31:0] instr_addr_o, instr_rdata_i = 32'h0000_0013;

  logic        data_req_o, data_gnt_i = 1, data_rvalid_i = 0, data_we_o;
  logic [3:0]  data_be_o;
  logic [31:0] data_addr_o, data_wdata_o, data_rdata_i = 32'd0;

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
    .irq_i(32'd0), .irq_ack_o(), .irq_id_o(),
    .debug_req_i(1'b0), .debug_havereset_o(), .debug_running_o(), .debug_halted_o(),
    .fetch_enable_i(1'b1), .core_sleep_o()
  );

  function automatic logic [31:0] rom(input logic [31:0] addr);
    case (addr[5:2])
      4'd0: return 32'h0420_0093; // addi x1, x0, 0x42
      4'd1: return 32'h0010_2023; // sw x1, 0(x0)
      default: return 32'h0000_006f; // j .
    endcase
  endfunction

  always @(posedge clk) begin
    instr_rvalid_i <= instr_req_o && instr_gnt_i;
    if (instr_req_o && instr_gnt_i) instr_rdata_i <= rom(instr_addr_o);
    data_rvalid_i  <= data_req_o && data_gnt_i;
  end

  logic saw_store = 0;
  always @(posedge clk) begin
    if (rst_n && data_req_o && data_we_o && data_wdata_o == 32'h0000_0042)
      saw_store <= 1'b1;
  end

  initial begin
    repeat (5) @(posedge clk);
    rst_n = 1;
    repeat (200) begin
      @(posedge clk);
      if (saw_store) begin
        $display("CV32E40P_SMOKE_OK");
        $finish;
      end
    end
    $fatal(1, "CV32E40P_SMOKE_TIMEOUT");
  end
endmodule
