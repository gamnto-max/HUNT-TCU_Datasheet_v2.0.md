module hunt_tcu_axi_lite import hunt_tcu_pkg::*; (
    input  logic clk, rst_n, awvalid, wvalid, arvalid,
    input  logic [3:0] awaddr, araddr,
    input  logic [31:0] wdata,
    input  logic ovf_flag, rng_flag, busy_flag,
    output logic awready, wready, bvalid, arready, rvalid,
    output logic [31:0] rdata,
    output mode_sel_e mode_sel,
    output logic core_en, soft_rst
);
    logic [31:0] ctrl_reg;
    assign {awready, wready, arready} = {awvalid, wvalid, arvalid};
    assign {soft_rst, core_en, mode_sel} = {ctrl_reg[3], ctrl_reg[2], mode_sel_e'(ctrl_reg[1:0])};
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) {ctrl_reg, bvalid, rvalid, rdata} <= '{32'h4, 1'b0, 1'b0, 32'h0};
        else begin
            if (awvalid && wvalid && awaddr == 4'h0) ctrl_reg <= wdata;
            bvalid <= awvalid && wvalid; rvalid <= arvalid;
            rdata <= (araddr == 4'h0) ? ctrl_reg : (araddr == 4'h4) ? {29'b0, rng_flag, ovf_flag, busy_flag} : CORE_ID_VAL;
        end
    end
endmodule
