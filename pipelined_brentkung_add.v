module pipelined_brentkung_add (
    input clk,
    input rst,
    input [15:0] a,
    input [15:0] b,
    output reg [16:0] sum
);

    wire [15:0] p, g;
    wire [15:0] cp1, cg1;

    // Intermediate wires for carry generation
    wire cp22, cg22, cp23, cg23, cp27, cg27;
    wire cp34, cg34, cp35, cg35, cp36, cg36, cp37, cg37;
    wire cp211, cg211, cp215, cg215, cp315, cg315;
    wire cp411, cg411, cp415, cg415;
    wire cp59, cg59, cp513, cg513;
    wire cp68, cg68, cp610, cg610, cp612, cg612, cp614, cg614;

    wire [15:0] s;
    reg [16:0] carry;

    // First Level (p, g, cp1, cg1)
    assign p = a ^ b;
    assign g = a & b;

    assign cp1[0] = p[0];
    assign cg1[0] = g[0];
    assign cp1[1] = p[1] & p[0];
    assign cg1[1] = (p[1] & g[0]) | g[1];
    assign cp1[2] = p[2];
    assign cg1[2] = g[2];
    assign cp1[3] = p[3] & p[2];
    assign cg1[3] = (p[3] & g[2]) | g[3];
    assign cp1[4] = p[4];
    assign cg1[4] = g[4];
    assign cp1[5] = p[5] & p[4];
    assign cg1[5] = (p[5] & g[4]) | g[5];
    assign cp1[6] = p[6];
    assign cg1[6] = g[6];
    assign cp1[7] = p[7] & p[6];
    assign cg1[7] = (p[7] & g[6]) | g[7];
    assign cp1[8] = p[8];
    assign cg1[8] = g[8];
    assign cp1[9] = p[9] & p[8];
    assign cg1[9] = (p[9] & g[8]) | g[9];
    assign cp1[10] = p[10];
    assign cg1[10] = g[10];
    assign cp1[11] = p[11];
    assign cg1[11] = g[11];
    assign cp1[12] = p[12];
    assign cg1[12] = g[12];
    assign cp1[13] = p[13] & p[12];
    assign cg1[13] = (p[13] & g[12]) | g[13];
    assign cp1[14] = p[14];
    assign cg1[14] = g[14];
    assign cp1[15] = p[15] & p[14];
    assign cg1[15] = (p[15] & g[14]) | g[15];

    // Carry Generation Tree
    assign cp22 = cp1[2] & cp1[1];
    assign cg22 = (cp1[2] & cg1[1]) | cg1[2];
    assign cp23 = cp1[3] & cp1[1];
    assign cg23 = (cp1[3] & cg1[1]) | cg1[3];
    assign cp27 = cp1[7] & cp1[5];
    assign cg27 = (cp1[7] & cg1[5]) | cg1[7];
    assign cp34 = cp1[4] & cp23;
    assign cg34 = (cp1[4] & cg23) | cg1[4];
    assign cp35 = cp1[5] & cp23;
    assign cg35 = (cp1[5] & cg23) | cg1[5];
    assign cp36 = cp1[6] & cp35;
    assign cg36 = (cp1[6] & cg35) | cg1[6];
    assign cp37 = cp27 & cp23;
    assign cg37 = (cp27 & cg23) | cg27;
    assign cp211 = cp1[11] & cp1[9];
    assign cg211 = (cp1[11] & cg1[9]) | cg1[11];
    assign cp215 = cp1[15] & cp1[11];
    assign cg215 = (cp1[15] & cg1[11]) | cg1[15];
    assign cp315 = cp215 & cp211;
    assign cg315 = (cp215 & cg211) | cg215;
    assign cp411 = cp211 & cp37;
    assign cg411 = (cp211 & cg37) | cg211;
    assign cp415 = cp315 & cp37;
    assign cg415 = (cp315 & cg37) | cg315;
    assign cp59 = cp1[9] & cp37;
    assign cg59 = (cp1[9] & cg37) | cg1[9];
    assign cp513 = cp1[13] & cp411;
    assign cg513 = (cp1[13] & cg411) | cg1[13];
    assign cp68 = cp1[8] & cp37;
    assign cg68 = (cp1[8] & cg37) | cg1[8];
    assign cp610 = cp1[10] & cp59;
    assign cg610 = (cp1[10] & cg59) | cg1[10];
    assign cp612 = cp1[12] & cp411;
    assign cg612 = (cp1[12] & cg411) | cg1[12];
    assign cp614 = cp1[14] & cp513;
    assign cg614 = (cp1[14] & cg513) | cg1[14];

    // Pipeline register for carry
    always @(posedge clk or posedge rst) begin
        if (rst)
            carry <= 0;
        else
            carry <= {
                cg415, cg614, cg513, cg612, cg411,
                cg610, cg59, cg68, cg37, cg36,
                cg35, cg34, cg23, cg22, cg1[1], cg1[0], 1'b0
            };
    end

    // Final sum generation
    assign s = p ^ carry[15:0];

    always @(posedge clk or posedge rst) begin
        if (rst)
            sum <= 0;
        else
            sum <= {carry[16], s};
    end

endmodule