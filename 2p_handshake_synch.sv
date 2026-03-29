module 2p_handshake_synch (
    input logic src_clk,
    input logic src_arst_n,
    input logic src_valid,
    output logic src_ready,
    input logic des_clk,
    input logic des_arst_n,
    output logic des_valid,
    input logic des_ready
);

logic src_toggle;
logic src_req;
logic des_ack_sync;
logic des_ack;

//1. SRC Generate the tooggle signal and synchronize it to the destination clock domain
//2. Destination detect the edge of the req and assert valid 
//3. Toggle the ack and sends back to the source domain  

assign src_toggle = src_valid && src_ready;
always_ff @(posedge src_clk or negedge src_arst_n) begin
    if (!src_arst_n) begin
        src_req <= 0;
    end else if(src_toggle) begin
        src_req <= ~src_req; 
    end
end

always_ff @(posedge src_clk or negedge src_arst_n) begin
    if (!src_arst_n) begin
        src_ready <= 0;
    end else if(src_toggle) begin
        src_ready <= 1'b0; 
    end else if(src_ack_sync && src_req) begin
        src_ready <= 1'b1; 
    end
end


cdc_synchronizer #)
    .WIDTH (1),
    .DEPTH (2)
) u_ack_sync (
    .clk      (src_clk),
    .rst_n    (src_arst_n),
    .data_in  (des_ack),
    .data_out (src_ack_sync)
);

cdc_synchronizer #)
    .WIDTH (1),
    .DEPTH (2)
) u_req_sync (
    .clk      (des_clk),
    .rst_n    (des_arst_n),
    .data_in  (src_req),
    .data_out (des_req_sync)
);



always_ff@(posedge des_clk or negedge des_arst_n) begin
    if (!des_arst_n) begin
        des_req_sync_d <= 0;
    end else begin
        des_req_sync_d <= des_req_sync ;
    end
end


always_ff@(posedge des_clk,negedge des_arst_n) begin
  if(!des_arst_n ) begin
    des_ack <= 1'b0 ;
  end else if(des_ready & des_valid) begin
    des_ack <= ~des_ack;
  end
end

assign des_valid = des_req_sync ^ des_req_sync_d ;






endmodule
