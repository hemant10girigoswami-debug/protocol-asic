module uart_tx #(
    parameter CLKS_PER_BIT = 521
) (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [7:0] data,
    input  wire       start,
    output reg        tx,
    output wire       busy
);
    reg [9:0]  shifter;
    reg [3:0]  bits_left;
    reg [15:0] count;

    assign busy = (bits_left != 0);

    always @(posedge clk) begin
        if (!rst_n) begin
            tx        <= 1'b1;
            shifter   <= 10'h3FF;
            bits_left <= 4'd0;
            count     <= 16'd0;
        end else if (bits_left == 0) begin
            if (start) begin
                shifter   <= {1'b1, data, 1'b0};
                bits_left <= 4'd10;
                count     <= CLKS_PER_BIT - 1;
                tx        <= 1'b0;
            end
        end else if (count != 0) begin
            count <= count - 1;
        end else begin
            tx        <= shifter[1];
            shifter   <= {1'b1, shifter[9:1]};
            bits_left <= bits_left - 1;
            count     <= CLKS_PER_BIT - 1;
        end
    end
endmodule