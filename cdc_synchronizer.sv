module cdc_synchronizer #(
    parameter WIDTH = 1,
    parameter DEPTH = 2
) (
    input wire clk,
    input wire rst_n,
    input wire [WIDTH-1:0] data_in,
    output reg [WIDTH-1:0] data_out
);

    reg [WIDTH-1:0] sync_reg [DEPTH-1:0];
    integer i;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i = 0; i < DEPTH; i = i + 1) begin
                sync_reg[i] <= {WIDTH{1'b0}};
            end
            data_out <= {WIDTH{1'b0}};
        end else begin
            sync_reg[0] <= data_in;
            for (i = 1; i < DEPTH; i = i + 1) begin
                sync_reg[i] <= sync_reg[i-1];
            end
            data_out <= sync_reg[DEPTH-1];
        end
    end

endmodule