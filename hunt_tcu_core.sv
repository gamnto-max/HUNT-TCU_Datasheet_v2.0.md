module hunt_tcu_core
    import hunt_tcu_pkg::*;
(
    input  logic        clk,
    input  logic        rst_n,
    input  logic        valid_in,
    input  mode_sel_e   mode_sel,
    input  q2_30_t      in_a,
    input  q2_30_t      in_b,
    output q2_30_t      out_a,
    output q2_30_t      out_b,
    output logic        valid_out,
    output logic        overflow_flag,
    output logic        range_err_flag
);

    q2_30_t x_sq, x_cu, x_4, x_5, x_6, x_7;
    q2_30_t sin_comb, cos_comb, sinh_comb, cosh_comb;
    q2_30_t next_out_a, next_out_b;
    logic   next_ovf, next_rng;

    always_comb begin
        x_sq = q_mul(in_a, in_a);
        x_cu = q_mul(x_sq, in_a);
        x_4  = q_mul(x_sq, x_sq);
        x_5  = q_mul(x_4, in_a);
        x_6  = q_mul(x_4, x_sq);
        x_7  = q_mul(x_6, in_a);

        // Parallel Deterministic Evaluation
        sin_comb  = q_mul(SIN_C1, in_a) + q_mul(SIN_C3, x_cu) + q_mul(SIN_C5, x_5) + q_mul(SIN_C7, x_7);
        cos_comb  = COS_C0 + q_mul(COS_C2, x_sq) + q_mul(COS_C4, x_4) + q_mul(COS_C6, x_6);

        sinh_comb = q_mul(SINH_C1, in_a) + q_mul(SINH_C3, x_cu) + q_mul(SINH_C5, x_5);
        cosh_comb = COSH_C0 + q_mul(COSH_C2, x_sq) + q_mul(COSH_C4, x_4);

        next_out_a = 32'sd0;
        next_out_b = 32'sd0;
        next_ovf   = 1'b0;
        next_rng   = 1'b0;

        case (mode_sel)
            MODE_SIN_COS: begin
                next_out_a = sin_comb;
                next_out_b = cos_comb;
            end

            MODE_TAN: begin
                if (in_a >= (Q2_30_HALF_PI - 32'sd1024)) begin
                    next_out_a = Q2_30_MAX;
                    next_ovf   = 1'b1;
                end else if (in_a <= (Q2_30_NEG_HPI + 32'sd1024)) begin
                    next_out_a = Q2_30_MIN;
                    next_ovf   = 1'b1;
                end else begin
                    next_out_a = q2_30_t'((q4_60_t'(sin_comb) <<< FRAC_BITS) / q4_60_t'(cos_comb));
                end
            end

            MODE_HYPERBOL: begin
                if ((in_a > 32'sh5448_0000) || (in_a < -32'sh5448_0000)) begin
                    next_out_a = (in_a >= 0) ? Q2_30_MAX : Q2_30_MIN;
                    next_out_b = Q2_30_MAX;
                    next_ovf   = 1'b1;
                    next_rng   = 1'b1;
                end else begin
                    next_out_a = sinh_comb;
                    next_out_b = cosh_comb;
                end
            end

            MODE_ATAN2: begin
                // First-order rational phase approximation for direct 1-CLK quadrant mapping
                if ((in_a == 32'sd0) && (in_b == 32'sd0)) begin
                    next_out_a = 32'sd0;
                end else if (in_b >= 32'sd0) begin
                    next_out_a = q2_30_t'((q4_60_t'(in_a) <<< FRAC_BITS) / (q4_60_t'(in_b) + (q4_60_t'((in_a >= 0 ? in_a : -in_a)) >>> 2) + 64'sd1));
                end else begin
                    next_out_a = (in_a >= 0) ? Q2_30_HALF_PI : Q2_30_NEG_HPI;
                end
            end
        endcase
    end

    // Single-Cycle Deterministic Register Stage (1-CLK)
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            out_a          <= 32'sd0;
            out_b          <= 32'sd0;
            valid_out      <= 1'b0;
            overflow_flag  <= 1'b0;
            range_err_flag <= 1'b0;
        end else begin
            valid_out      <= valid_in;
            if (valid_in) begin
                out_a          <= next_out_a;
                out_b          <= next_out_b;
                overflow_flag  <= next_ovf;
                range_err_flag <= next_rng;
            end
        end
    end

endmodule
