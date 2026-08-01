interface apb_intf(input bit clock);
   
   //properties
   bit PCLK;
   logic PRESET_n;
   logic [2:0]PADDR;
   logic PWRITE;
   logic PSEL;
   logic PENABLE;
   logic [7:0]PWDATA;
   logic [7:0]PRDATA;
   logic PREADY;
   logic PSLVERR;
   
   assign PCLK = clock;
   
   clocking apb_drv_cb @(posedge clock);
      
	  default input #1 output #1;
		  output PRESET_n;
		  output PADDR;
		  output PWDATA;
		  output PWRITE;
		  output PSEL;
		  output PENABLE;
		  input PRDATA;
		  input PREADY;
		  input PSLVERR;
		endclocking 
	
	clocking apb_mon_cb @(posedge clock);
	  
	  default input#1 output#1;
	    input PRESET_n;
		input PSEL;
		input PENABLE;
		input PWDATA;
		input PWRITE;
		input PADDR;
		input PRDATA;
		input PSLVERR;
		input PREADY;
    endclocking 
	
	modport APB_DRV_MP (clocking apb_drv_cb);
	modport APB_MON_MP (clocking apb_mon_cb);
	
endinterface 