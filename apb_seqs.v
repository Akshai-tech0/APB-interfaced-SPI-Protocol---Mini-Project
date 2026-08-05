class base_seqs extends uvm_sequence #(apb_xtn);
    `uvm_object_utils(apb_seqs)
	
	function new(string name="apb_seqs");
		super.new(name);
	endfunction
	
endclass

//lsb

class cpol0_cpha0_lsb extends base_seqs;
	`uvm_object_utils(cpol0_cpha0_lsb)
	
	function new(string name="cpol0_cpha0_lsb");
		super.new(name);
	endfunction
	
	task body();
		begin
			req = apb_xtn :: type_id :: create("req");

			//CONTROL REGISTER1
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b000;PWDATA==8'b11110001;})
			finish_item(req);

			//CONTROL REGISTER2
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b001;PWDATA == 8'b00000000;})
			finish_item(req);

			//BAUDRATE REGISTER
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b010;PWDATA== 8'b00010001;})
			finish_item(req);

			//DATA REGISTER
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b101;PWDATA==8'd50;})
			finish_item(req);

		end
	endtask
endclass

class cpol0_cpha1_lsb extends base_seqs;
	`uvm_object_utils(cpol0_cpha1_lsb)
	
	function new(string name="cpol0_cpha1_lsb");
		super.new(name);
	endfunction
	
	task body();
		begin
			req = apb_xtn :: type_id :: create("req");

			//CONTROL REGISTER1
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b000;PWDATA==8'b11110011;})
			finish_item(req);

			//CONTROL REGISTER2
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b001;PWDATA == 8'b00000000;})
			finish_item(req);

			//BAUDRATE REGISTER
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b010;PWDATA== 8'b00010001;})
			finish_item(req);

			//DATA REGISTER
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b101;PWDATA==8'd50;})
			finish_item(req);

		end
	endtask
endclass

class cpol1_cpha0_lsb extends base_seqs;
	`uvm_object_utils(cpol1_cpha0_lsb)
	
	function new(string name="cpol1_cpha0_lsb");
		super.new(name);
	endfunction
	
	task body();
		begin
			req = apb_xtn :: type_id :: create("req");

			//CONTROL REGISTER1
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b000;PWDATA==8'b11110101;})
			finish_item(req);

			//CONTROL REGISTER2
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b001;PWDATA == 8'b00000000;})
			finish_item(req);

			//BAUDRATE REGISTER
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b010;PWDATA== 8'b00010001;})
			finish_item(req);

			//DATA REGISTER
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b101;PWDATA==8'd50;})
			finish_item(req);

		end
	endtask
endclass

class cpol1_cpha1_lsb extends base_seqs;
	`uvm_object_utils(cpol1_cpha1_lsb)
	
	function new(string name="cpol1_cpha1_lsb");
		super.new(name);
	endfunction
	
	task body();
		begin
			req = apb_xtn :: type_id :: create("req");

			//CONTROL REGISTER1
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b000;PWDATA==8'b11110111;})
			finish_item(req);

			//CONTROL REGISTER2
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b001;PWDATA == 8'b00000000;})
			finish_item(req);

			//BAUDRATE REGISTER
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b010;PWDATA== 8'b00010011;})
			finish_item(req);

			//DATA REGISTER
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b101;PWDATA==8'd50;})
			finish_item(req);

		end
	endtask
endclass

//msb

class cpol0_cpha0_msb extends base_seqs;
	`uvm_object_utils(cpol0_cpha0_msb)
	
	function new(string name="cpol0_cpha0_msb");
		super.new(name);
	endfunction
	
	task body();
		begin
			req = apb_xtn :: type_id :: create("req");

			//CONTROL REGISTER1
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b000;PWDATA==8'b11110000;})
			finish_item(req);

			//CONTROL REGISTER2
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b001;PWDATA == 8'b00000000;})
			finish_item(req);

			//BAUDRATE REGISTER
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b010;PWDATA== 8'b00010001;})
			finish_item(req);

			//DATA REGISTER
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b101;PWDATA==8'd50;})
			finish_item(req);

		end
	endtask
endclass

class cpol0_cpha1_msb extends base_seqs;
	`uvm_object_utils(cpol0_cpha1_msb)
	
	function new(string name="cpol0_cpha1_msb");
		super.new(name);
	endfunction
	
	task body();
		begin
			req = apb_xtn :: type_id :: create("req");

			//CONTROL REGISTER1
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b000;PWDATA==8'b11110010;})
			finish_item(req);

			//CONTROL REGISTER2
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b001;PWDATA == 8'b00000000;})
			finish_item(req);

			//BAUDRATE REGISTER
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b010;PWDATA== 8'b00010001;})
			finish_item(req);

			//DATA REGISTER
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b101;PWDATA==8'd50;})
			finish_item(req);

		end
	endtask
endclass

class cpol1_cpha0_msb extends base_seqs;
	`uvm_object_utils(cpol1_cpha0_msb)
	
	function new(string name="cpol1_cpha0_msb");
		super.new(name);
	endfunction
	
	task body();
		begin
			req = apb_xtn :: type_id :: create("req");

			//CONTROL REGISTER1
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b000;PWDATA==8'b11110100;})
			finish_item(req);

			//CONTROL REGISTER2
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b001;PWDATA == 8'b00000000;})
			finish_item(req);

			//BAUDRATE REGISTER
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b010;PWDATA== 8'b00010001;})
			finish_item(req);

			//DATA REGISTER
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b101;PWDATA==8'd50;})
			finish_item(req);

		end
	endtask
endclass

class cpol1_cpha1_msb extends base_seqs;
	`uvm_object_utils(cpol1_cpha1_msb)
	
	function new(string name="cpol1_cpha1_msb");
		super.new(name);
	endfunction
	
	task body();
		begin
			req = apb_xtn :: type_id :: create("req");

			//CONTROL REGISTER1
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b000;PWDATA==8'b11110110;})
			finish_item(req);

			//CONTROL REGISTER2
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b001;PWDATA == 8'b00000000;})
			finish_item(req);

			//BAUDRATE REGISTER
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b010;PWDATA== 8'b00010011;})
			finish_item(req);

			//DATA REGISTER
			start_item(req);
			assert(req.randomize() with {PWRITE==1'b1; PADDR==3'b101;PWDATA==8'd50;})
			finish_item(req);

		end
	endtask
endclass