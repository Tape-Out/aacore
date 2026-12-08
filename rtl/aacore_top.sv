`timescale 1ns/1ps
module aacore_top (
  input  logic        clk,
  input  logic        rst_n,
  input  logic        imem_we,
  input  logic [5:0]  imem_addr,
  input  logic [31:0] imem_wdata,
  output logic        done_o,
  output logic        err_o,
  output logic [63:0] result_o
);
  logic [31:0] imem [0:63];
  logic [63:0] dmem [0:63];
  logic [63:0] xreg [0:31];
  logic [5:0]  pc;

  always_ff @(posedge clk) begin
    if (imem_we) imem[imem_addr] <= imem_wdata;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      pc <= 6'd0;
      done_o <= 1'b0;
      err_o <= 1'b0;
      result_o <= 64'd0;
      for (int i = 0; i < 32; i++) xreg[i] <= 64'd0;
      for (int i = 0; i < 64; i++) dmem[i] <= 64'd0;
    end else if (!done_o) begin
      logic [31:0] ir;
      logic [4:0] rd, rn, rm;
      ir = imem[pc];
      rd = ir[4:0];
      rn = ir[9:5];
      rm = ir[20:16];
      if ((ir & 32'hFFE00000) == 32'hD2800000) begin
        // MOVZ Xd, #imm16
        if (rd != 5'd31) xreg[rd] <= {48'd0, ir[20:5]};
        pc <= pc + 6'd1;
      end else if ((ir & 32'hFFE0FC00) == 32'h8B000000) begin
        // ADD Xd, Xn, Xm
        if (rd != 5'd31) xreg[rd] <= xreg[rn] + xreg[rm];
        pc <= pc + 6'd1;
      end else if ((ir & 32'hFFE0FC00) == 32'hCB000000) begin
        // SUB Xd, Xn, Xm
        if (rd != 5'd31) xreg[rd] <= xreg[rn] - xreg[rm];
        pc <= pc + 6'd1;
      end else if ((ir & 32'hFFC00000) == 32'hF9000000) begin
        // STR Xt, [Xn]
        dmem[xreg[rn][8:3]] <= xreg[rd];
        pc <= pc + 6'd1;
      end else if ((ir & 32'hFFC00000) == 32'hF9400000) begin
        // LDR Xt, [Xn]
        if (rd != 5'd31) xreg[rd] <= dmem[xreg[rn][8:3]];
        result_o <= dmem[xreg[rn][8:3]];
        pc <= pc + 6'd1;
      end else if (ir == 32'hD4400000) begin
        // HLT #0
        done_o <= 1'b1;
      end else begin
        err_o <= 1'b1;
        done_o <= 1'b1;
      end
    end
  end
endmodule
