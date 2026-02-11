module spi_baud_generator (input PCLK,PRESET_n,input [1:0]spi_mode_i,input spiswai_i,input [2:0] sppr_i,spr_i,input cpol_i,cpha_i,ss_i,output reg sclk_o,miso_receive_sclk_o,miso_receive_sclk0_o,mosi_send_sclk_o,mosi_send_sclk0_o,output [11:0]BaudRateDivisor_o);
  
  parameter RUN = 2'b0, WAIT = 2'd1, STOP = 2'd2;
  wire  pre_sclk_s;
  reg [11:0]count_s;
  
  assign BaudRateDivisor_o = ((sppr_i+1'b1)*(2**(spr_i+1))); //logic for BaudRateDivisor
  
  assign pre_sclk_s = (cpol_i)?1'b1:1'b0; // logic for pre_sclk_s which is applied if in case of reset 
  
	
  always @(posedge PCLK or negedge PRESET_n) // logic for sclk_o and counting(serial clock output from SPI core)
   begin 
    if (!PRESET_n) //Active low reset
	begin 
	count_s <= 12'b0;
	sclk_o  <= pre_sclk_s;
	end
	else if ((!ss_i) && (!spiswai_i) && ((spi_mode_i == RUN) || (spi_mode_i == WAIT))) //RUN and WAIT declared as parameters in top module 
	begin 
	  if (count_s == ((BaudRateDivisor_o/2)-1))//toggles for half the baud rate
	    begin
		sclk_o  <= ~sclk_o;
		count_s <= 12'b0;
		end
	  else
	    begin
		sclk_o  <= sclk_o;
		count_s <= count_s + 1'b1;
		end 
	 end
	 else
	   begin
	    sclk_o  <= pre_sclk_s;
		count_s <= 12'b0;
		end 
	end 
	
	//sequencial logic for MISO Flags 
	always @(posedge PCLK or negedge PRESET_n)
	begin
	 if (!PRESET_n)
	  {miso_receive_sclk0_o,miso_receive_sclk_o} <= 2'b0;
	 
	 else if ((!cpha_i && cpol_i)||(cpha_i && !cpol_i))
	  begin 
	    miso_receive_sclk_o <= 1'b0;
	    if (sclk_o)
		 begin
		    if (count_s == ((BaudRateDivisor_o/2)-1))
			begin 
			
			miso_receive_sclk0_o <= 1'b1;
			end 
			else
			begin
			//miso_receive_sclk_o <= 1'b0;
			miso_receive_sclk0_o <= 1'b0;
			end 
			end
		 else
		  begin
		   //miso_receive_sclk_o <= 1'b0;
		   miso_receive_sclk0_o <= 1'b0;
		   end 
		end
		
		
	 else if ((!cpha_i && !cpol_i)||(cpha_i && cpol_i))
	  begin 
	    miso_receive_sclk0_o <= 1'b0;
	    if (!sclk_o)
		 begin
		    if (count_s == ((BaudRateDivisor_o/2)-1))
			begin 
			
			miso_receive_sclk_o <= 1'b1; end 
			else
			begin
			//miso_receive_sclk0_o <= 1'b0;
			miso_receive_sclk_o <= 1'b0;
			end 
			end
		else
		begin 
		 //miso_receive_sclk0_o <= 1'b0;
		 miso_receive_sclk_o <= 1'b0;
		 end 
		end
	end
	
	//seqential logic for MOSI Flags
	always @(posedge PCLK or negedge PRESET_n)
     begin
	    if (!PRESET_n)
	    {mosi_send_sclk0_o,mosi_send_sclk_o} <= 2'b0;
	 
	    else if ((!cpha_i && cpol_i)||(cpha_i && !cpol_i))
	     begin 
		 mosi_send_sclk_o <= 1'b0;
	     if (sclk_o)
		  begin
		    if (count_s == ((BaudRateDivisor_o/2)-2)) begin
			mosi_send_sclk0_o <= 1'b1;
			 end 
			else
			 begin 
			 mosi_send_sclk0_o <= 1'b0;
			 //mosi_send_sclk_o <= 1'b0;
			 end 
			end
		 else
		  begin
		    mosi_send_sclk0_o <= 1'b0;
			//mosi_send_sclk_o <= 1'b0;
			end 
		 end
	    
		else if ((!cpha_i && !cpol_i)||(cpha_i && cpol_i))
	     begin 
		  mosi_send_sclk0_o <= 1'b0;
	      if (!sclk_o)
		   begin
		    if (count_s == ((BaudRateDivisor_o/2)-2)) begin 
			
			mosi_send_sclk_o <= 1'b1; end
			else
			begin 
			//mosi_send_sclk0_o <= 1'b0;
			mosi_send_sclk_o <= 1'b0; end
			end
		  else
		   begin
		    //mosi_send_sclk0_o <= 1'b0;
		    mosi_send_sclk_o <= 1'b0;
		end
		end
	end
	endmodule 