module spi_slave_select(input PRESET_n,PCLK,mstr_i,send_data_i,spiswai_i,input [1:0]spi_mode_i, input [11:0] BaudRateDivisor_i, output reg receive_data_o,ss_o, output tip_o);
  
  //parameters
    parameter RUN =2'b0, WAIT = 2'd1, STOP = 2'd2;
  //internal signals
  reg [15:0]count_s;
  wire [15:0]target_s;
  reg rcv_s;
  
  //continious assignment for target and tip
  assign target_s = (8*BaudRateDivisor_i);
  assign tip_o    = ~ss_o; //transfer in progress
  
  //sequential logic for receive_data_o signals
  always @(posedge PCLK or negedge PRESET_n)
  begin
    if (!PRESET_n)
	receive_data_o <= 1'b0;
	else
	receive_data_o <= rcv_s;
	end
	
  //sequential logic for rcv_s,ss_o,counter
  always@(posedge PCLK or negedge PRESET_n)
  begin
    if (!PRESET_n)  //logic for reset 
	  begin
	   count_s <= 16'hFFFF;
		ss_o    <= 1'b1;
		rcv_s   <= 1'b0;
		end
	
	else if ((mstr_i) && ((spi_mode_i == RUN) || ((spi_mode_i == WAIT) && (!spiswai_i))))//made change here
	  begin
	    rcv_s <= 1'b0;
	    if (send_data_i)
		  begin
		    ss_o    <= 1'b0;
			count_s <= 16'b0;
			end
		else if (count_s < (target_s - 1))
		  begin
		    ss_o    <= 1'b0;
			count_s <= count_s + 1'b1;
			end
		else if (count_s == (target_s - 1))
		  begin
		    rcv_s    <= 1'b1; //data reception is completed
			 count_s  <= 16'hFFFF; //to reset the counter 
          ss_o     <= 1'b1;			
			end
		else
		  begin
		    ss_o     <= 1'b1;
			rcv_s    <= 1'b0;
			count_s  <= 16'hFFFF;
			end
		end
		
	else
	  begin
	    ss_o   <= 1'b1;
		rcv_s  <= 1'b0;
		count_s<= 16'hFFFF;
		end
		
	end

endmodule 
		