module spi_slave_select_tb();

  reg PCLK,PRESET_n,mstr_i,spiswai_i,send_data_i;
  reg [11:0] BaudRateDivisor_i;
  reg [1:0]  spi_mode_i;
  wire receive_data_o,ss_o,tip_o;
  
  //instantiation
  spi_slave_select DUT(PRESET_n,PCLK,mstr_i,send_data_i,spiswai_i,spi_mode_i,BaudRateDivisor_i,receive_data_o,ss_o,tip_o);
  
  
  initial
		begin
			PCLK = 1'b1;
			forever #5 PCLK = ~PCLK;
		end
		
	task reset;
		begin
			@(negedge PCLK)
			PRESET_n =1'b0;
			@(negedge PCLK)
			PRESET_n =1'b1;
		end
	endtask
	
	task initialize;
		begin
			mstr_i=1'b0;
			spiswai_i=1'b0;
			spi_mode_i=2'b00;
			send_data_i=1'b0;
			BaudRateDivisor_i=12'b0;
		end
	endtask
	
	task inputs;
		begin
			@(negedge PCLK)
			mstr_i      =1'b1;
			spiswai_i   =1'b0;
			spi_mode_i  =2'b01;
			send_data_i =1'b1;
			@(negedge PCLK)
			send_data_i =1'b0;
		end
	endtask
	
	initial
		begin
			initialize;
			reset;
			inputs;
			BaudRateDivisor_i=12'd8;
		end
		
		
	initial
		#1000 $finish();
		
endmodule