////////////////////////////////////////////////////////////////////////////////
// Module Name : adder_tree4
// Description : 4-input signed INT32 adder tree (4 -> 2 -> 1)
//
// - Structure : (products[0] + products[1]) + (products[2] + products[3])
////////////////////////////////////////////////////////////////////////////////

module adder_tree4 (
    input  logic signed [31:0]  products [0:3],

    output logic signed [31:0]  sum
);

logic signed [31:0] pair_sum [0:1];

// Level 1: 2개씩 pair 합산
assign pair_sum[0] = products[0] + products[1];
assign pair_sum[1] = products[2] + products[3];

// Level 2: 최종 합산
assign sum = pair_sum[0] + pair_sum[1];

endmodule
