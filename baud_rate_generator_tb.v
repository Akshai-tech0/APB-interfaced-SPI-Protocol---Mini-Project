module spi_baud_rate_generator_tb();
    
	//declaring inputs and outputs
	reg PCLK,PRESET_n,cpol_i,cpha_i,spiswai_i,ss_i;
	reg [1:0] spi_mode_i;
	reg [2:0] spr_i,sppr_i;
	wire sclk_o,miso_receive_sclk0_o,miso_receive_sclk_o,mosi_send_sclk_o,mosi_send_sclk0_o;
	wire [11:0] BaudRateDivisor_o;
	
	//instantiation
	spi_baud_generator DUT (PCLK,PRESET_n,spi_mode_i,spiswai_i,sppr_i,spr_i,cpol_i,cpha_i,ss_i,sclk_o,miso_receive_sclk_o,miso_receive_sclk0_o,mosi_send_sclk_o,mosi_send_sclk0_o,BaudRateDivisor_o);
	
	//clock generation
	initial
	  begin
	    PCLK = 1'b1;
		forever #5 PCLK = ~PCLK;
		end
	
	//initialisation
	task init;
	 begin
	    {spiswai_i,cpha_i,cpol_i} = 3'b0;
		//PRESET_n       = 1'b1;
		spi_mode_i     = 2'b0;
		{sppr_i,spr_i} = 6'b0;
		ss_i           = 1'b1;
		end
		endtask 
		
	//task for stimulus
	task stimuli(input j,k);
	 begin 
	    @(negedge PCLK) 
		begin
		ss_i    = 1'b0;
		sppr_i  = 1'b1;
		spr_i   = 1'b1;
		cpol_i    = j;
		cpha_i    = k;
		end
	end
   endtask	
	
	//task for reset
	task reset;
	 begin
	    //@(negedge PCLK) 
		PRESET_n = 1'b0;
		@(negedge PCLK)
		PRESET_n = 1'b1;
	end
	endtask 
	
	//process 
	initial
	  begin
	    init;
		reset;
		stimuli(1,1);
		#200;
		stimuli(0,1);
		#200;
		stimuli(0,0);
		#200;
		stimuli(1,0);
		#50;
		$finish;
		end
		
	initial
	    $monitor ("BaudRateDivisor = %d", BaudRateDivisor_o);
	
	endmodule 
		
		