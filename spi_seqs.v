class base_seqs extends uvm_sequence #(spi_xtn);
    `uvm_object_utils(spi_seqs)
	
	function new(string name="spi_seqs");
		super.new(name);
	endfunction
	
endclass

//lsb

class spi_cpol0_cpha0_lsb extends base_seqs;
	`uvm_object_utils(spi_cpol0_cpha0_lsb)
	
	function new(string name="spi_cpol0_cpha0_lsb");
		super.new(name);
	endfunction
	
	task body();
		begin
			req = spi_xtn :: type_id :: create("req");

			// randomize mosi
			start_item(req);
			assert(req.randomize())
			finish_item(req);
		end
	endtask
endclass

class spi_cpol0_cpha1_lsb extends base_seqs;
	`uvm_object_utils(spi_cpol0_cpha1_lsb)
	
	function new(string name="spi_cpol0_cpha1_lsb");
		super.new(name);
	endfunction
	
	task body();
		begin
			req = spi_xtn :: type_id :: create("req");

			// randomize mosi
			start_item(req);
			assert(req.randomize())
			finish_item(req);
		end
	endtask
endclass

class spi_cpol1_cpha0_lsb extends base_seqs;
	`uvm_object_utils(spi_cpol1_cpha0_lsb)
	
	function new(string name="spi_cpol1_cpha0_lsb");
		super.new(name);
	endfunction
	
	task body();
		begin
			req = spi_xtn :: type_id :: create("req");

			// randomize mosi
			start_item(req);
			assert(req.randomize())
			finish_item(req);
		end
	endtask
endclass

class spi_cpol1_cpha1_lsb extends base_seqs;
	`uvm_object_utils(spi_cpol1_cpha1_lsb)
	
	function new(string name="spi_cpol1_cpha1_lsb");
		super.new(name);
	endfunction
	
	task body();
		begin
			req = spi_xtn :: type_id :: create("req");

			// randomize mosi
			start_item(req);
			assert(req.randomize())
			finish_item(req);
		end
	endtask
endclass

//msb

class spi_cpol0_cpha0_msb extends base_seqs;
	`uvm_object_utils(spi_cpol0_cpha0_msb)
	
	function new(string name="spi_cpol0_cpha0_msb");
		super.new(name);
	endfunction
	
	task body();
		begin
			req = spi_xtn :: type_id :: create("req");

			// randomize mosi
			start_item(req);
			assert(req.randomize())
			finish_item(req);
		end
	endtask
endclass

class spi_cpol0_cpha1_msb extends base_seqs;
	`uvm_object_utils(spi_cpol0_cpha1_msb)
	
	function new(string name="spi_cpol0_cpha1_msb");
		super.new(name);
	endfunction
	
	task body();
		begin
			req = spi_xtn :: type_id :: create("req");

			// randomize mosi
			start_item(req);
			assert(req.randomize())
			finish_item(req);
		end
	endtask
endclass

class spi_cpol1_cpha0_msb extends base_seqs;
	`uvm_object_utils(spi_cpol1_cpha0_msb)
	
	function new(string name="spi_cpol1_cpha0_msb");
		super.new(name);
	endfunction
	
	task body();
		begin
			req = spi_xtn :: type_id :: create("req");

			// randomize mosi
			start_item(req);
			assert(req.randomize())
			finish_item(req);
		end
	endtask
endclass

class spi_cpol1_cpha1_msb extends base_seqs;
	`uvm_object_utils(spi_cpol1_cpha1_msb)
	
	function new(string name="spi_cpol1_cpha1_msb");
		super.new(name);
	endfunction
	
	task body();
		begin
			req = spi_xtn :: type_id :: create("req");

			// randomize mosi
			start_item(req);
			assert(req.randomize())
			finish_item(req);
		end
	endtask
endclass