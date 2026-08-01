class apb_driver extends uvm_driver #(apb_xtn);

  `uvm_component_utils(apb_driver)
   
   //prperties
   apb_agent_config apb_cfg;
   virtual apb_intf.APB_DRV_MP apb_if;
   
   //new function
   function new (string name ="apb_driver", uvm_component parent);
       super.new(name,parent);
	endfunction
	
	//build phase
	function void build_phase (uvm_phase phase);
	 
	 if(!uvm_config_db #(apb_agent_config)::get(this,"","apb_agent_config",apb_cfg))
	    `uvm_fatal(get_type_name(),"No config")
	super.build_phase(phase);
	endfunction
	
	//connect phase
	function void connect_phase(uvm_phase phase);
	    
		apb_if = apb_cfg.apb_if;
	super.connect_phase(phase);
    endfunction

    //run_phase
    task run_phase(uvm_phase phase);
   	    reset_dut();   //calling reset task
		forever
		   begin
		      seq_item_port.get_next_item(req);
			  sent_to_dut(req);  //user defined task
			  seq_item_port.item_done();
			end 
	endtask
	
	task reset_dut();
	   @(apb_if.apb_drv_cb);
	      apb_if.apb_drv_cb.PRESET_n <= 1'b0;
		  repeat(3) @(apb_if.apb_drv_cb);
		  apb_if.apb_drv_cb.PRESET_n <= 1'b1;
	endtask
	 
	//user defined task 
	task sent_to_dut(apb_xtn xtn);
	    @(apb_if.apb_drv_cb);
		   apb_if.apb_drv_cb.PRESET_n <= 1'b1;
		   apb_if.apb_drv_cb.PSEL     <= 1'b1;
		   apb_if.apb_drv_cb.PENABLE  <= 1'b0;  //setup phase
		   apb_if.apb_drv_cb.PADDR    <= xtn.PADDR;
		   apb_if.apb_drv_cb.PWRITE   <= xtn.PWRITE;
		//check for write or read operation
		if(xtn.PWRITE)
		   apb_if.apb_drv_cb.PWDATA   <= xtn.PWDATA;
		
		@(apb_if.apb_drv_cb) //wait for next cycle
		  apb_if.apb_drv_cb.PENABLE    <= 1'b1;
		  wait (apb_if.apb_drv_cb.PREADY);
		  if(!xtn.PWRITE)
		     xtn.PRDATA <= apb_if.apb_drv_cb.PRDATA;
			 `uvm_info(get_type_name(),$sformatf("The transaction set sent to DUT is",xtn.sprint()),UVM_LOW);
		apb_cfg.apb_drv_cnt++;
		apb_if.apb_drv_cb.PENABLE <= 1'b0;
		apb_if.apb_drv_cb.PSEL    <= 1'b0;
	endtask 
	
	function void report_phase (uvm_phase phase);
        `uvm_info(get_type_name(),$sformatf("The driver drives",apb_cfg_drv.cnt),UVM_LOW);
		super.report_phase(phase);
	endfunction
	
endclass
		   
		
		
	
	