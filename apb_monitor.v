class apb_monitor extends uvm_monitor;
   
    `uvm_component_utils(apb_monitor)
	
	virtual apb_intf.APB_MON_MP apb_if;
	apb_agent_config apb_cfg;
	uvm_analysis_port#(apb_xtn) monitor_port;
    
	function new (string name = "apb_monitor", uvm_component parent);
	    super.new(name,parent);
		monitor_port = new("monitor_port",this);
    endfunction
	
	//build_phase
	function void build_phase(uvm_phase phase);
	   
	   if (!uvm_config_db #(apb_agent_config)::get(this,"","apb_agent_config",apb_cfg))
	       `uvm_fatal(get_type_name(),"No config details");
	super.build_phase(phase);
	endfunction
	
	//connect phase
	function void connect_phase(uvm_phase phase);
	   
	   apb_if = apb_cfg.apb_if;
	   super.connect_phase(phase);
	endfunction
	
	//run phase
	task run_phase(uvm_phase phase);
	  forever
	    begin
	      collect_data();
		end
	endtask
	
	//user defined task 
	task collect_data();
	    apb_xtn xtn;
		xtn = apb_xtn::type_id::create("xtn");
		wait (apb_if.apb_mon_cb.PSEL && apb_if.apb_mon_cb.PENABLE);
		  xtn.PRESET_n = apb_if.apb_mon_cb.PRESET_n;
		  xtn.PADDR    = apb_if.apb_mon_cb.PADDR;
		  xtn.PWRITE   = apb_if.apb_mon_cb.PWRITE;
		  xtn.PSEL     = apb_if.apb_mon_cb.PSEL;
		  xtn.PENABLE  = apb_if.apb_mon_cb.PENABLE;
		  if(xtn.PWRITE)
		    xtn.PWDATA = apb_if.apb_mon_cb.PWDATA;
		  else
		    xtn.PRDATA = apb_if.apb_mon_cb.PRDATA;
		    xtn.PREADY   = apb_if.apb_mon_cb.PREADY;
		    xtn.PSLVRR   = apb_if.apb_mon_cb.PSLVERR;
			`uvm_info(get_type_name(),$sformatf("Monitored singals are",xtn.sprint(),UVM_LOW))
			monitor_port.write(xtn);
		    apb_cfg.apb_mon_rcvd_txn_cnt++;
			@(apb_if.apb_mon_cb);
	endtask 
	
endclass

		  
		  