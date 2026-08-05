class apb_txn extends uvm_sequence_item;
    `uvm_object_utils(apb_txn)

	//properties

	rand bit PRESET_n;
	rand bit PWRITE;
	bit PSEL;
	bit PENABLE;
	rand bit [2:0] PADDR;
	rand bit [7:0] PWDATA;
	bit [7:0] PRDATA;
	bit PREADY;
	bit PSLVERR;

	//constraints

	constraint valid_address { if(!PWRITE)
								  PADDR inside {[0:3],5};
							   else
								  PADDR inside {[0:2],5};
							 }

	constraint valid_reset { PRESET_n dist{0:=1, 1:=99}; }

	//constructor new

	function new(string name="apb_txn");
		super.new(name);
	endfunction


	//methods

	function void do_print(uvm_printer printer);
		super.do_print(printer);

		printer.print_field("PRESET_n",this.PRESET_n,1,UVM_BIN);
		printer.print_field("PWRITE",this.PWRITE,1,UVM_BIN);
		printer.print_field("PSEL",this.PSEL,1,UVM_BIN);
		printer.print_field("PENABLE",this.PENABLE,1,UVM_BIN);
		printer.print_field("PADDR",this.PADDR,3,UVM_BIN);
		printer.print_field("PWDATA",this.PWDATA,8,UVM_BIN);
		printer.print_field("PRDATA",this.PRDATA,8,UVM_BIN);
		printer.print_field("PREADY",this.PREADY,1,UVM_BIN);
		printer.print_field("PSLVERR",this.PSLVERR,1,UVM_BIN);

	 endfunction
endclass