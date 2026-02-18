module shift_reg (
    input PCLK, PRESET_n, SS_i, send_data_i,lsbfe_i,cpha_i, cpol_i,miso_receive_sclk_i,miso_receive_sclk0_i,mosi_receive_sclk_i,mosi_receive_sclk0_i,input  [7:0] data_mosi_i,input miso_i,receive_data_i,
    output reg       mosi_o,
    output reg [7:0] data_miso_o
);

    reg [7:0] shift_reg,temp_reg;
    reg [2:0] tx_cnt_lsb,tx_cnt_msb,rx_cnt_lsb,rx_cnt_msb;

    wire tx_edge_sel;
    wire rx_edge_sel;

   
    // Edge selection based on CPOL & CPHA
    
    assign tx_edge_sel = ((!cpha_i && cpol_i) || (cpha_i && !cpol_i));
    assign rx_edge_sel = tx_edge_sel;   

    
    // Load shift register
   
    always @(posedge PCLK or negedge PRESET_n) begin
        if (!PRESET_n)
            shift_reg <= 8'd0;
        else if (send_data_i)
            shift_reg <= data_mosi_i;
    end

   
    // Transmit Logic (MOSI)
    
    always @(posedge PCLK or negedge PRESET_n) begin
        if (!PRESET_n) begin
            mosi_o      <= 1'b0;
            tx_cnt_lsb  <= 3'd0;
            tx_cnt_msb  <= 3'd7;
        end
        else if (!SS_i) begin

            // Select correct SCLK edge
            if (tx_edge_sel) begin
                if (lsbfe_i) begin
                    if (mosi_receive_sclk_i) begin
                        mosi_o     <= shift_reg[tx_cnt_lsb];
                        tx_cnt_lsb <= tx_cnt_lsb + 1'b1;
                    end
                end
                else begin
                    if (mosi_receive_sclk_i) begin
                        mosi_o     <= shift_reg[tx_cnt_msb];
                        tx_cnt_msb <= tx_cnt_msb - 1'b1;
                    end
                end
            end
            else begin
                if (lsbfe_i) begin
                    if (mosi_receive_sclk0_i) begin
                        mosi_o     <= shift_reg[tx_cnt_lsb];
                        tx_cnt_lsb <= tx_cnt_lsb + 1'b1;
                    end
                end
                else begin
                    if (mosi_receive_sclk0_i) begin
                        mosi_o     <= shift_reg[tx_cnt_msb];
                        tx_cnt_msb <= tx_cnt_msb - 1'b1;
                    end
                end
            end
        end
        else begin
            // Reset counters when SS inactive
            tx_cnt_lsb <= 3'd0;
            tx_cnt_msb <= 3'd7;
        end
    end

   
    // Receive Logic (MISO)
   
    always @(posedge PCLK or negedge PRESET_n) begin
        if (!PRESET_n) begin
            rx_cnt_lsb <= 3'd0;
            rx_cnt_msb <= 3'd7;
        end
        else if (!SS_i) begin

            if (rx_edge_sel) begin
                if (lsbfe_i) begin
                    if (miso_receive_sclk_i) begin
                        temp_reg[rx_cnt_lsb] <= miso_i;
                        rx_cnt_lsb <= rx_cnt_lsb + 1'b1;
                    end
                end
                else begin
                    if (miso_receive_sclk0_i) begin
                        temp_reg[rx_cnt_msb] <= miso_i;
                        rx_cnt_msb <= rx_cnt_msb - 1'b1;
                    end
                end
            end
            else begin
                if (lsbfe_i) begin
                    if (miso_receive_sclk_i) begin
                        temp_reg[rx_cnt_lsb] <= miso_i;
                        rx_cnt_lsb <= rx_cnt_lsb + 1'b1;
                    end
                end
                else begin
                    if (miso_receive_sclk0_i) begin
                        temp_reg[rx_cnt_msb] <= miso_i;
                        rx_cnt_msb <= rx_cnt_msb - 1'b1;
                    end
                end
            end
        end
        else begin
            rx_cnt_lsb <= 3'd0;
            rx_cnt_msb <= 3'd7;
        end
    end

    
    // Latch received data
   
    always @(posedge PCLK or negedge PRESET_n) begin
        if (!PRESET_n)
            data_miso_o <= 8'd0;
        else if (receive_data_i)
            data_miso_o <= temp_reg;
    end

endmodule
