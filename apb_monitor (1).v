class apb_mon extends uvm_monitor;

	`uvm_component_utils(apb_mon)

	apb_config apb_cfg;

	uvm_analysis_port #(apb_txn) monitor_port;

	virtual apb_intf.APB_MON_MP apb_if;

	extern function new(string name="apb_mon",uvm_component parent);
	extern function void build_phase(uvm_phase phase);
	extern function void connect_phase(uvm_phase phase);
	extern task run_phase(uvm_phase phase);
	extern task collect_data();

endclass

function apb_mon::new(string name="apb_mon",uvm_component parent);
	super.new(name,parent);
	monitor_port=new("monitor_port",this);
endfunction

//---------------build phase--------------
function void apb_mon::build_phase(uvm_phase phase);
	super.build_phase(phase);

	if(!uvm_config_db #(apb_config)::get(this,"","apb_config",apb_cfg))
	`uvm_fatal(get_type_name(), "error while getting apb_config")
endfunction

//------------connect phase-----------------

function void apb_mon::connect_phase(uvm_phase phase);
	super.connect_phase(phase);
	apb_if=apb_cfg.apb_if;
endfunction

//-----------run phase--------------------

task apb_mon::run_phase(uvm_phase phase);
	super.run_phase(phase);

	forever
		begin
		 collect_data();
		end
endtask


//-------------collect data------------

task apb_mon::collect_data();
	apb_txn txn;

	txn=apb_txn::type_id::create("txn");

	//wait for both PENABLE and PREADY to become high
	//collect all the address and control information

	wait(apb_if.apb_mon_cb.PENABLE && apb_if.apb_mon_cb.PREADY)
	txn.PRESET_n=apb_if.apb_mon_cb.PRESET_n;
	txn.PADDR=apb_if.apb_mon_cb.PADDR;
	txn.PWRITE=apb_if.apb_mon_cb.PWRITE;
	txn.PSEL=apb_if.apb_mon_cb.PSEL;
	txn.PENABLE=apb_if.apb_mon_cb.PENABLE;
	//check for PWRITE, if true collect PWDATA
	//else collect PRDATA
	if(apb_if.apb_mon_cb.PWRITE)
		txn.PWDATA=apb_if.apb_mon_cb.PWDATA;
	else
		txn.PRDATA=apb_if.apb_mon_cb.PRDATA;
	txn.PREADY=apb_if.apb_mon_cb.PREADY;
	txn.PSLVERR=apb_if.apb_mon_cb.PSLVERR;
	`uvm_info(get_type_name(),$sformatf("The Data collected from APB monitor is \n %s",txn.sprint()),UVM_LOW)

	monitor_port.write(txn);
	apb_cfg.apb_mon_rcvd_txn_cnt++;
	@(apb_if.apb_mon_cb);

endtask