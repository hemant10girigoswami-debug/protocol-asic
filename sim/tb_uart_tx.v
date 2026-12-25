`timescale 1ns/1ps
module tb_uart_tx;
    localparam N = 8;
    reg clk = 0, rst_n = 0, start = 0;
    reg [7:0] data = 8'h41;
    wire tx, busy;
    reg [9:0] expected, got;
    integer i;

    uart_tx #(.CLKS_PER_BIT(N)) dut (
        .clk(clk), .rst_n(rst_n), .data(data),
        .start(start), .tx(tx), .busy(busy)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("uart_tx.vcd");
        $dumpvars(0, tb_uart_tx);
        expected = {1'b1, 8'h41, 1'b0};
        repeat (3) @(negedge clk);
        rst_n = 1;
        @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;
        repeat (N/2) @(posedge clk);
        for (i = 0; i < 10; i = i + 1) begin   
            got[i] = tx;
            repeat (N) @(posedge clk);
        end
        if (got === expected) $display("PASS");
        else $display("FAIL: got %b, expected %b", got, expected);
        $finish;
    end
endmodule