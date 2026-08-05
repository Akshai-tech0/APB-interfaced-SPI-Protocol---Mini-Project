class spi_scoreboard extends uvm_scoreboard;
	`uvm_component_utils(spi_scoreboard)
	
	//properties
	uvm_tlm_analysis_fifo #(apb_xtn) fifo_apb[];
	uvm_tlm_analysis_fifo #(spi_xtn) fifo_spi[];
	spi_env_config m_cfg;
	
	uvm_status_e status;
	bit [7:0] data;
	spi_reg_block spi_rg_blk ;
			//handle for xtn cls for apb host and spi slave coverage
	apb_xtn apb_cov_data;
	spi_xtn spi_cov_data;
	
	apb_xtn a_xtn;
	spi_xtn s_xtn;
	
	int data_verified_cnt;
	
	bit reset_case;
	bit [1:0] low_pwr_case;
	bit [7:0] cntr_rg1,cntr_rg2,baud_rg,status_rg,data_rg;
	
	//cover Groups for apb host;
	covergroup apb_cover_group;
		option.per_instance = 1;

		Reset   : coverpoint apb_cov_data.PRESETn{bins rst={0,1};};
		Addr    : coverpoint apb_cov_data.PADDR{bins addr={0,1,2,3,5};}; //PADDR to write/read registers
		Selx    : coverpoint apb_cov_data.PSEL{bins sel={0,1};}; // APB master Slave Select
		Enable  : coverpoint apb_cov_data.PENABLE{bins enb={0,1};}; // APB Enable
		Write   : coverpoint apb_cov_data.PWRITE{bins wrt={0,1};}; // Indicates write or read
		Ready   : coverpoint apb_cov_data.PREADY{bins rdy={0,1};}; //PREADY signal
		Error   : coverpoint apb_cov_data.PSLVERR{bins err={0,1};}; //PERROR Signal
		Wdata   : coverpoint apb_cov_data.PWDATA{bins wdata_low={[8'h00:8'h0f]};
												 bins wdata_high={[8'hf0:8'hff]};}; // Write data
		Rdata   : coverpoint apb_cov_data.PRDATA{bins rdata_low={[8'h00:8'h0f]};
												 bins rdata_high={[8'hf0:8'hff]};}; // Read Data

		//Crosses
		Selx_Enable: cross Selx, Enable;
		Selx_Enable_Ready: cross Selx, Enable, Ready;
	endgroup

	//cover Groups for spi slave;
	covergroup spi_cover_group;
		option.per_instance = 1;

		slave_select : coverpoint spi_cov_data.ss {bins ss={0,1};} // SPI Slave Select
		miso_data    : coverpoint spi_cov_data.miso {bins miso_low={[8'h00:8'h0f]};
													 bins miso_high={[8'h1f:8'hff]};} // Master In Slave Out data
		mosi_data    : coverpoint spi_cov_data.mosi {bins mosi_low={[8'h00:8'h0f]};
													 bins mosi_high={[8'h1f:8'hff]};} // Master Out Slave In data
		spi_int_req  : coverpoint spi_cov_data.spi_inpt_req {bins inpt[]={0,1};}
	endgroup

	//fn new constructor 
	function new(string name="spi_scoreboard",uvm_component parent);
		super.new(name,parent);
	endfunction
	
	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		
		if(!uvm_config_db #(spi_env_config)::get(this,"","spi_env_config",m_cfg))
			`uvm_fatal(get_type_name(),"cannot get m_cfg from uvm_config_db")
			
		fifo_apb=new[m_cfg.no_of_apb_agent];		//dymanic so have to cheak no of agents
		fifo_spi=new[m_cfg.no_of_spi_agent];
		
		foreach(fifo_apb[i])		//for each of the agent have to create appropriate memory
			fifo_apb[i]=new($sformatf("fifo_apb[%0d]",i),this);
		foreach(fifo_spi[i])
			fifo_spi[i]=new($sformatf("fifo_spi[%0d]",i),this);
	endfunction
		
	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		spi_rg_blk=m_cfg.spi_rg_blk;
	endfunction
	
	task run_phase(uvm_phase phase);			//both apb and spi transaction will get parllely
		fork
			begin
				forever			//to get apb transaction from apb monitor
					begin
						fifo_apb[0].get(a_xtn);		//store it in local handle a_xtn
						apb_cov_data=a_xtn;
						apb_cover_group.sample();
						compare_data1(a_xtn);
					end
			end
			begin
				forever			//to get spi transaction from spi monitor
					begin
						fifo_spi[0].get(s_xtn);
						spi_cov_data=s_xtn;
						spi_cover_group.sample();
						`uvm_info(get_type_name(),$sformatf("scoreboard: \n spi_xtn=\n%s",s_xtn.sprint()),UVM_LOW)
						compare_data(a_xtn)
					end
			end
		join
	endtask	
	
	//comparision logic for apb side
	task compare_data(apb_xtn a_xtn);
		wait(s_xtn!=null);
		wait(a_xtn!=null);

		if(a_xtn.PWRITE && (a_xtn.PADDR == 3'b101))			//if pwrite is high and addr is data register(101)
			begin
				$display("Score Board Report");
				if(a_xtn.PWDATA == s_xtn.mosi)			//check for mosi data
					`uvm_info(get_type_name(), "MOSI Data Comparision is successfull", UVM_LOW)
				else
					`uvm_error(get_type_name(), "MOSI Data Comparision is failed")
				`uvm_info(get_type_name(), $sformatf("Scoreboard : \n Apb xtn = \n%s,\n Spi xtn=\n%s", a_xtn.sprint(), s_xtn.sprint()), UVM_LOW)
				
			end
	endtask

	//comparision logic for spi_side
	task compare_data1(apb_xtn a_xtn);
		wait(s_xtn!=null);
		
		if((!a_xtn.PWRITE) && (a_xtn.PADDR == 3'b101))
			begin
				$display("Score Board Report");
				if(a_xtn.PRDATA == s_xtn.miso)
				`uvm_info(get_type_name(), "MISO Data Comparision is successfull", UVM_LOW)
				else
				`uvm_error(get_type_name(), "MISO Data Comparision is failed")
			end
	endtask
	