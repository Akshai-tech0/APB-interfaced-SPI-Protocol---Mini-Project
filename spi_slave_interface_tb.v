module spi_slave_interface_tb();
     
	 //declaring input and outputs
	 
	reg PCLK,PRESET_n; 
	reg [2:0]PADDR_i; 
	reg PWRITE_i,PSEL_i, PENABLE_i;
	reg [7:0] PWDATA_i,miso_data_i; 
	reg ss_i, receive_data_i,tip_i;
	wire mstr_o,cpol_o,cpha_o,lsbfe_o,spiswai_o;
	wire spi_interrupt_request_o,send_data_o;
	wire [7:0] mosi_data_o;
	wire [2:0] spi_mode_o ;
	wire PREADY_o,PSLVERR_o;
	wire [2:0] spr_o,sppr_o; 
    wire [7:0] PRDATA_o);
	
	//instantiation
	spi_slave_interface DUT (  PCLK,PRESET_n,PADDR_i, PWRITE_i,PSEL_i,
                            PENABLE_i, PWDATA_i,miso_data_i,ss_i, receive_data_i,tip_i,
	                         mstr_o,cpol_o,cpha_o,lsbfe_o,spiswai_o,spi_interrupt_request_o,send_data_o,
	                        mosi_data_o,spi_mode_o, PREADY_o,PSLVERR_o,spr_o,sppr_o,PRDATA_o);
	
	//clock generation
	initial
	   begin
	    PCLK = 1'b1;
		forever #5 PCLK = ~PCLK;
		end
	
	//tasks
	//reset
	task rst;
	   begin
	    @(negedge PCLK)
		   PRESET_n = 1'b0;
		@(negedge PCLK)
		   PRESET_n = 1'b1;
		end
		endtask 
	
    //initialisation	
	task init;
	    begin
          PRESET_n = 1'b1;
		  //PADDR_i  = 3'b0;
		  PWDATA_i =  8'b0;
		  PSEL_i   = 1'b0;
		  PENABLE_i= 1'b0;
		  PWRITE_i = 1'b0;
		  ss_i     = 1'b1;
		  miso_data_i = 8'b0;
		  receive_data_i = 1'b0;
		  tip_i     = 1'b0;
		end
		endtask 
		
	//write operation in control register 1
	task wr_cr1( input [7:0]a);
	    begin
		//setup mode
		@(negedge PCLK)
		PADDR_i     = 3'b000;
		PSEL_i      = 1'b1;
		PENABLE_i   = 1'b0;
		PWRITE_i    = 1'b1;
		PWDATA_i    = a;
		//enable mode
		@(negedge PCLK)
		PENABLE_i   = 1'b1;
		@(negedge PCLK)
		PENABLE_i   = 1'b0;
		PSEL_i      = 1'b0; //back to idle phase
		end
		endtask
		
	//write operation in control register 2
	task wr_cr2 (input [7:0]b);
	    begin
		//setup mode
		@(negedge PCLK)
		PADDR_i     = 3'b001;
		PSEL_i      = 1'b1;
		PENABLE_i   = 1'b0;
		PWRITE_i    = 1'b1;
		PWDATA_i    = b;
		//enable mode
		@(negedge PCLK)
		PENABLE_i   = 1'b1;
		@(negedge PCLK)
		PENABLE_i   = 1'b0;
		PSEL_i      = 1'b0; //back to idle phase
		end
		endtask
		
	//write operation in baud register
	task wr_baud (input c);
	    begin
		//setup mode
		@(negedge PCLK)
		PADDR_i     = 3'b010;
		PSEL_i      = 1'b1;
		PENABLE_i   = 1'b0;
		PWRITE_i    = 1'b1;
		PWDATA_i    = c;
		//enable mode
		@(negedge PCLK)
		PENABLE_i   = 1'b1;
		@(negedge PCLK)
		PENABLE_i   = 1'b0;
		PSEL_i      = 1'b0; //back to idle phase
		end
		endtask
		
	//write operation in data register
	task wr_data (input d);
	    begin
		//setup mode
		@(negedge PCLK)
		PADDR_i     = 3'b100;
		PSEL_i      = 1'b1;
		PENABLE_i   = 1'b0;
		PWRITE_i    = 1'b1;
		PWDATA_i    = d;
		//enable mode
		@(negedge PCLK)
		PENABLE_i   = 1'b1;
		@(negedge PCLK)
		PENABLE_i   = 1'b0;
		PSEL_i      = 1'b0; //back to idle phase
		end
		endtask
		
	//read operation in control register 1
	task rd(input [2:0] addr);
	    begin
		//setup mode
		@(negedge PCLK)
		PADDR_i     = addr;
		PSEL_i      = 1'b1;
		PENABLE_i   = 1'b0;
		PWRITE_i    = 1'b0;
		//enable mode
		@(negedge PCLK)
		PENABLE_i   = 1'b1;
		@(negedge PCLK)
		PENABLE_i   = 1'b0;
		PSEL_i      = 1'b0; //back to idle phase
		end
		endtask
		
	initial 
	    begin
		init;
		rst;
		wr_cr1(8'10011100);
		rd(3'b000);
		wr_cr2(8'b00110101);
		rd(3'b001);
		wr_baud(8'b11110101);
		rd(3'b010);
		rd(3'b011);
		wr_data(8'b11100010)
		rd(3'b100);
		end
		
	initial
	    begin
		$monitor ("Control Register 1 comprises of %b",DUT.ctrl_reg1);
		$monitor ("Control Register 1 comprises of %b",DUT.ctrl_reg2);
		$monitor ("Control Register 1 comprises of %b",DUT.baud_reg);
		$monitor ("Control Register 1 comprises of %b",DUT.status_reg);
		$monitor ("Control Register 1 comprises of %b",DUT.data_reg);
		end
		
	initial
	    begin
		#1000;
		$finish;
		end
	
	endmodule