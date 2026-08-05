class apb_drv extends uvm_driver;

    `uvm_component_utils(apb_drv)

    virtual apb_intf.APB_DRV_MP apb_if;
    apb_config apb_cfg;

	extern function new(string name="apb_drv",uvm_component parent);
	extern function void build_phase(uvm_phase phase);
	extern function void connect_phase(uvm_phase phase);
	extern task run_phase(uvm_phase phase);
	extern task reset_dut();
	extern task sent_to_dut(apb_txn txn);

endclass


function apb_drv::new(string name="apb_drv",uvm_component parent);
	super.new(name,parent);
endfunction

//---------build phase-----------

function void apb_drv::build_phase(uvm_phase phase);
	super.build_phase(phase);

	if(!uvm_config_db #(apb_config)::get(this,"","apb_config",apb_cfg)
	`uvm_fatal(get_type_name(),"error while getting the apb_config")
endfunction

//---------connect phase--------

function void apb_drv::connect_phase(uvm_phase phase);
   super.connect_phase(phase);
   apb_if=apb_cfg.apb_if;
endfunction

//------------run phase---------

task apb_drv::run_phase(uvm_phase phase);
	super.run_phase(phase);
	reset_dut();
	forever
		begin
			seq_item_port.get_next_item(req);
			send_to_dut(req);
			seq_item_port.item_done();
		end
endtask

//--------------reset dut-----------

task apb_drv::reset_dut();

	//reset logic
	@(apb_if.apb_drv_cb);
	apb_if.apb_drv_cb.PRESET_n<=1'b0;

	repeat(3)
	@(apb_if.apb_drv_cb);
	apb_if.apb_drv_cb.PRESET_n<=1'b1;

endtask

//--------------send to dut-------------

task apb_drv::send_to_dut(apb_txn txn);

	@(apb_if.apb_drv_cb);
	apb_if.apb_drv_cb.PRESET_n<=1'b1;
	apb_if.apb_drv_cb.PSEL<=1'b1;
	apb_if.apb_drv_cb.PENABLE<=1'b0;

	apb_if.apb_drv_cb.PADDR<=txn.PADDR;
	apb_if.apb_drv_cb.PWRITE<=txn.PWRITE;
	//check for PWRITE, if true then send PWDATA
	//else receive the PRDATA next cycle

	if(txn.PWRITE)
	apb_if.apb_drv_cb.PWDATA<=txn.PWDATA;
	//wait for next cycle and make PENABLE as high
	@(apb_if.apb_drv_cb);
	apb_if.apb_drv_cb.PENABLE<=1'b1;
	wait(apb_if.apb_drv_cb.PREADY);
	if(txn.PWRITE==1'b0)
	txn.PRDATA=apb_if.apb_drv_cb.PRDATA;
	`uvm_info(get_type_name(), $sformatf("The Transaction send to DUT is \n %s",txn.sprint()),UVM_LOW)
	apb_cfg.apb_drv_sent_txn_cnt++;

	apb_if.apb_drv_cb.PSEL<=1'b0;
	apb_if.apb_drv_cb.PENABLE<=1'b0;

endtask