// Processing Element (PE)
module pe (
    input clk, reset,
    input [7:0] a_in, b_in,
    input [15:0] sum_in,
    output reg [7:0] a_out, b_out,
    output reg [15:0] sum_out
);
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            a_out <= 0; b_out <= 0; sum_out <= 0;
        end else begin
            a_out <= a_in;
            b_out <= b_in;
            sum_out <= sum_in + (a_in * b_in);
        end
    end
endmodule

// Simplified 4x4 Systolic Array (Expand to 8x8)
module systolic_array_4x4 (
    input clk, reset,
    input [7:0] a_row0, a_row1, a_row2, a_row3, // Injected from left
    input [7:0] b_col0, b_col1, b_col2, b_col3, // Injected from top
    output [15:0] result00, result11, result22, result33 // Diagonals represent the matrix multiply results
);
    // Wire matrices for connections
    wire [7:0] a_h [0:3][0:4];
    wire [7:0] b_v [0:4][0:3];
    wire [15:0] s [0:3][0:3];

    // Initialize edges
    assign a_h[0][0] = a_row0; assign a_h[1][0] = a_row1; assign a_h[2][0] = a_row2; assign a_h[3][0] = a_row3;
    assign b_v[0][0] = b_col0; assign b_v[0][1] = b_col1; assign b_v[0][2] = b_col2; assign b_v[0][3] = b_col3;

    genvar i, j;
    generate
        for (i = 0; i < 4; i = i + 1) begin : ROWS
            for (j = 0; j < 4; j = j + 1) begin : COLS
                pe pe_inst (
                    .clk(clk), .reset(reset),
                    .a_in(a_h[i][j]), .b_in(b_v[i][j]), 
                    .sum_in((i==0) ? 16'b0 : s[i-1][j]), // Accumulate from top
                    .a_out(a_h[i][j+1]), .b_out(b_v[i+1][j]),
                    .sum_out(s[i][j])
                );
            end
        end
    endgenerate

    assign result00 = s[3][0]; // Based on timing of data injections, results appear at specific PEs
    assign result11 = s[3][1];
    assign result22 = s[3][2];
    assign result33 = s[3][3];
endmodule
