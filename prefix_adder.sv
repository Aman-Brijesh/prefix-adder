module genpop(
    input logic A,
    input logic B,
    output logic P,
    output logic G
);

assign G = A&B;
assign P = A^B;

endmodule



module prefixCell (
    input logic Gk, //high 
    input logic Pk,
    input logic Gj, //low
    input logic Pj,
    output logic Gout,
    output logic Pout
);
assign Gout = Gk|(Pk&Gj);
assign Pout = Pk&Pj;

endmodule



module greyCell(
    input logic Gk,
    input logic Pk,
    input logic Gj,
    output logic Gout
);

assign Gout = Gk|(Pk&Gj);

endmodule


module brentkung8 #(
    parameter int WIDTH =32 
) (
    input logic [WIDTH-1:0] A,
    input logic [WIDTH-1:0] B,
    input logic Cin,
    output logic [WIDTH-1:0] Sum,
    output logic Cout
);

localparam int STAGES =$clog2(WIDTH) ;

logic [WIDTH-1:0] G_stage [0:STAGES];
logic [WIDTH-1:0] P_stage [0:STAGES];
logic [WIDTH:0]C;

genvar i;

//Generation Stage

generate
    for(i=0;i<WIDTH;i++) begin
        genpop gp(
            .A(A[i]),
            .B(B[i]),
            .P(P_stage[0][i]),
            .G(G_stage[0][i])
        );
    end
endgenerate

//Stages Generation
genvar s,j;

generate
    for (s =1 ;s<=STAGES ;s++ ) begin
        localparam int DIST = (1<<(s-1));
        localparam int SPAN = (1<<s);

        for(j=0;j<WIDTH;j++) begin
            if(j>=DIST && (j%SPAN) == (SPAN-1)) begin
                prefixCell pc(
                    .Gk(G_stage[s-1][j]),
                    .Pk(P_stage[s-1][j]),
                    .Gj(G_stage[s-1][j-DIST]),
                    .Pj(P_stage[s-1][j-DIST]),
                    .Gout(G_stage[s][j]),
                    .Pout(P_stage[s][j])
                );
            end
            else begin
                assign G_stage[s][j] = G_stage[s-1][j];
                assign P_stage[s][j] = P_stage[s-1][j];
            end
        end
    end
endgenerate

assign C[0] = Cin;
genvar k;

generate
    for(k=0;k<WIDTH;k++) begin
        greyCell gc(
            .Gk(G_stage[STAGES][k]),
            .Pk(P_stage[STAGES][k]),
            .Gj(C[k]),
            .Gout(C[k+1])
        );
    end
endgenerate

assign Cout = C[WIDTH];
assign Sum = P_stage[0] ^ C[WIDTH-1:0];


endmodule