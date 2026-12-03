package hunt_tcu_pkg;

    parameter int DATA_WIDTH = 32;
    parameter int FRAC_BITS  = 30;
    parameter logic [31:0] CORE_ID_VAL = 32'h4854_0200;

    typedef logic signed [DATA_WIDTH-1:0] q2_30_t;
    typedef logic signed [2*DATA_WIDTH-1:0] q4_60_t;

    typedef enum logic [1:0] {
        MODE_SIN_COS  = 2'b00,
        MODE_ATAN2    = 2'b01,
        MODE_TAN      = 2'b10,
        MODE_HYPERBOL = 2'b11
    } mode_sel_e;

    localparam q2_30_t Q2_30_MAX      = 32'sh7FFF_FFFF;
    localparam q2_30_t Q2_30_MIN      = 32'sh8000_0000;
    localparam q2_30_t Q2_30_ONE      = 32'sh4000_0000;
    localparam q2_30_t Q2_30_HALF_PI  = 32'sh6487_ED51; // +1.57079632679
    localparam q2_30_t Q2_30_NEG_HPI  = 32'sh9B78_12AF; // -1.57079632679

    // Minimax Polynomial Coefficients (Scaled Q2.30)
    localparam q2_30_t SIN_C1 = 32'sh4000_0000; //  1.000000000
    localparam q2_30_t SIN_C3 = 32'shF555_5555; // -0.166666667 (-1/3!)
    localparam q2_30_t SIN_C5 = 32'sh0222_2222; // +0.008333333 (+1/5!)
    localparam q2_30_t SIN_C7 = 32'shFFF2_FA15; // -0.000198413 (-1/7!)

    localparam q2_30_t COS_C0 = 32'sh4000_0000; //  1.000000000
    localparam q2_30_t COS_C2 = 32'shE000_0000; // -0.500000000 (-1/2!)
    localparam q2_30_t COS_C4 = 32'sh02AA_AAAB; // +0.041666667 (+1/4!)
    localparam q2_30_t COS_C6 = 32'shFFEA_5C02; // -0.001388889 (-1/6!)

    localparam q2_30_t SINH_C1 = 32'sh4000_0000; // +1.0
    localparam q2_30_t SINH_C3 = 32'sh0AAA_AAAB; // +1/6
    localparam q2_30_t SINH_C5 = 32'sh0222_2222; // +1/120

    localparam q2_30_t COSH_C0 = 32'sh4000_0000; // +1.0
    localparam q2_30_t COSH_C2 = 32'sh2000_0000; // +1/2
    localparam q2_30_t COSH_C4 = 32'sh02AA_AAAB; // +1/24

    function automatic q2_30_t q_mul(input q2_30_t a, input q2_30_t b);
        q4_60_t prod;
        prod = q4_60_t'(a) * q4_60_t'(b);
        return q2_30_t'((prod + (64'sd1 <<< (FRAC_BITS - 1))) >>> FRAC_BITS);
    endfunction

endpackage
