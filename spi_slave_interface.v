module spi_slave_interface ( input PCLK,PRESET_n,input [2:0]PADDR_i,input PWRITE_i,PSEL_i,
                            PENABLE_i,input [7:0] PWDATA_i,miso_data_i, input ss_i, receive_data_i,tip_i,
	                        output mstr_o,cpol_o,cpha_o,lsbfe_o,spiswai_o,output reg spi_interrupt_request_o,send_data_o,
	                        mosi_data_o,spi_mode_o,output PREADY_o,PSLVERR_o, output [2:0] spr_o,sppr_o, output reg [7:0] PRDATA_o);
	   //declaring input and output ports
	   
	   //declaring internal registers
	   reg [7:0] ctrl_reg1,
	             ctrl_reg2,
				 baud_reg,
				 status_reg,
				 data_reg;
		
		//declaring internal wires and registers (for unassigned bits of registers)
		wire spie,spe,sptie,ssoe; //ctrl register 1 fields
		wire modfen; //ctrl register 2 fields except bidirectional bits
		wire spif,sptef; //status register
		reg modf;
		
		parameter cr2_mask = 8'b00011011;
		parameter baud_mask= 8'b01110111; //to mask the unused bits of respective registers
		
		//parameter for APB states
		parameter IDLE = 2'b00, SETUP = 2'b01, ENABLE = 2'b10;
		//parameter for SPI modes
		parameter RUN = 3'b001,WAIT = 3'b010, STOP = 3'b100 //cold encoding
		
		//declare enable signal
		wire rd_en, wr_en
		
		//assigning enable signal
		assign wr_en = (PWRITE_i && (PENABLE_i))?1'b1:1'b0;
		assign rd_en = (!PWRITE_i && (PENABLE_i))?1'b1:1'b0;
		
		//elements of ctrl 1 register
		assign lsbfe_o = ctrl_reg1[0];
		assign ssoe    = ctrl_reg1[1];
		assign cpha_o  = ctrl_reg1[2];
		assign cpol_o  = ctrl_reg1[3];
		assign mstr_o  = ctrl_reg1[4];
		assign sptie   = ctrl_reg1[5];
		assign spe     = ctrl_reg1[6];
		assign spie    = ctrl_reg1[7];
		
		//logic for ctrl_reg1 logic
		always @(posedge PCLK or negedge PRESET_n)
		  begin
		    if (!PRESET_n)
			  ctrl_reg1 <= 8'd4;
			else if (wr_en)
				  begin
					if (PADDR_i == 3'd0)
					  ctrl_reg1 <= PWDATA_i;
					else 
					  ctrl_reg1 <= ctrl_reg1;
					end
			else
			   ctrl_reg1 <= ctrl_reg1;
		    end
			
		//elements of ctrl 2 register
		assign modfen = ctrl_reg2[4];
		assign spiswai= ctrl_reg2[1];
		
		//logic for control register 2
		always @(posedge PCLK or negedge PRESET_n)
		  begin
		    if (!PRESET_n)
			  ctrl_reg2 <= 8'd0;
			else if (wr_en)
			  begin
			    if (PADDR_i == 3'b001)
				  ctrl_reg2 <= ((PWDATA_i) & (cr2_mask)) ;
				else
				  ctrl_reg2 <= ctrl_reg2;
				end
			else
			  ctrl_reg2 <= ctrl_reg2;
			end
		
		//baud_reg elements
		assign sppr_o = baud_reg[6:4];
		assign spr_o  = baud_reg[2:0];
		
		//logic for baud register
		always @(posedge PCLK or negedge PRESET_n)
		  begin
		    if (!PRESET_n)
			  baud_reg <= 8'd0;
			else if (wr_en)
			  begin
			    if (PADDR_i == 3'b010)
				  baud_reg <= ((PWDATA_i) & (cr2_mask)) ;
				else
				  baud_reg <= baud_reg;
				end
			else
			  baud_reg <= baud_reg;
			end
			
	    //status register elements
		assign sptef = (data_reg == 8'b0)?1'b1:1'b0;
		assign spif  = (data_reg != 8'b0)?1'b1:1'b0;
		
		always @(posedge PCLK)
		 begin
		    if ((!ss_i) && (mstr_o) && (modfen) && (!ssoe))
			   modf <= 1'b1;
			else
			   modf <= 1'b0;
		    end
		
		//logic for status register
		always @(posedge PCLK or negedge PRESET_n)
		  begin
		    if (!PRESET_n)
			  status_reg <= 8'b00100000;
			else
			  status_reg <= {spif,1'b0,sptef,modf,4'b0);
			end
		
		//logic for data register (read and write operations)
		always @(posedge PCLK or negedge PRESET_n)
		  begin
		    if (!PRESET_n)
			   data_reg <= 8'b0;
			else if (wr_en)  //write operation 
			  begin
			    if (PADDR_i == 3'b101)
				  data_reg <= PWDATA_i;
				else
				  data_reg <= data_reg;
				end
			else if (!wr_en) //read operation 
			  begin
			    if ((data_reg == PWDATA_i) && (data_reg != PWDATA_i) && ((spi_mode_o == RUN) || (spi_mode_o == RUN)))
				  data_reg <= 8'b0;
				else 
				  begin
				    if ((receive_data_i)&&((spi_mode_o == RUN) || (spi_mode_o == WAIT)))
					   data_reg <= miso_data_i;
				    else
					   data_reg <= data_reg;
					end
			  end
			  
		//logic for FSMs
		//logic for APB FSM
		  //present state sequential logic
		reg [1:0] apb_next_state,apb_state; 
		always @(posedge PCLK or negedge PRESET_n)
		  begin
		    if (!PRESET_n)
			  apb_state <= IDLE;
			else
			  apb_state <= apb_next_state;
			end
			
		//combinatinal current state logic
		always @(*)
		  begin
		    apb_next_state = IDLE;
		    case (apb_state)
			
			IDLE    : if ((PSEL_i) && (!PENABLE_i))
			            apb_next_state = SETUP;
					  else
					    apb_next_state = IDLE;
			SETUP   : if ((PSEL_i)&&(PENABLE_i))
			            apb_next_state = ENABLE;
					  else if ((PSEL_i) && (!PENABLE_i))
			            apb_next_state = SETUP;
					  else
					    apb_next_state = IDLE;
			ENABLE  : if (PSEL_i && (!PENABLE_i))
			            apb_next_state = SETUP;
					  else
					    apb_next_state = IDLE;
			endcase
			end
		
		//logic for SPI FSM
		//present state sequential logic
		reg [2:0] spi_mode_o, spi_next_state;
		always @ (posedge PCLK or negedge PRESET_n)
		    begin
			    if (!PRESET_n)
				spi_mode_o <= RUN;
				else
				spi_mode_o <= spi_next_state;
				end
		
        //next state cobinational logic 		
		always @ (*)
		    begin
			    spi_next_state = RUN;
			    case (spi_mode_o)
					RUN   : if (!spe)
								spi_next_state = WAIT;
							else
								spi_next_state = RUN;
							end
					WAIT   : if (spiswai)
							   spi_next_state = STOP;
							 else if (!spe)
							   spi_next_state = WAIT;
							 else
							   spi_next_state = RUN;
					STOP   : if (!spiswai)
					          spi_next_state = WAIT;
							 else
							   spi_next_state = RUN;
							   
				endcase
			end
			
		//logic for PREADY_o signal
		assign PREADY_o = (apb_state == ENABLE)? 1'b1:1'b0;
		
		//logic for PSLVERR_o
		assign PSLVERR_o = (apb_state == ENABLE)? ~tip_i:1'b0;
			
		//logic for PRDATA_o
		always @(*)
            begin
                if (rd_en)
                    begin
                        PRDATA_o <= 8'b0;
                        case (PADDR_i)
                        3'b000   : PRDATA_o <= ctrl_reg1;
						3'b001   : PRDATA_o <= ctrl_reg2;
						3'b010   : PRDATA_o <= baud_reg;
						3'b011   : PRDATA_o <= status_reg;
						3'b100   : PRDATA_o <= data_reg;
						endcase 
					end
				else
				   PRDATA_o <= 8'b0;
			end
		
		//logic for send_data_o signal
		always @(posedge PCLK or negedge PRESET_n)
		    begin
			    if (!PRESET_n)
                    send_data_o <= 1'b0;
                else
				    begin
					   if (!wr_en)
					      begin
						     if ((data_reg == PWDATA_i) && (data_reg != miso_data_i) && ((spi_mode_o == RUN)||(spi_mode_o == WAIT)))
							    send_data_o <= 1'b1;
							 else
							    send_data_o <= 1'b0;
					        end
						else
						   send_data_o <= 1'b0;
						end
				end
		
		//logic for mosi_data_o
		always @(posedge PCLK or negedge PRESET_n)
		    begin
			    if (!PRESET_n)
				    mosi_data_o <= 8'b0;
				else
				    begin
					    if ((data_reg == PWDATA_i)&&(data_reg != miso_data_i)&&((spi_mode_o == RUN) || (spi_mode_o == WAIT)))
						   mosi_data_o <= data_reg;
						else
						   mosi_data_o <= mosi_data_o;
						end
				end
		
		//logic for spi_interrupt_request_o
		always @(*)
		    begin
			    if ((!spie) && (!sptie))
			        spi_interrupt_request_o = 1'b0;
				else
				   begin
				      if ((!sptie)&&(spie))
					    spi_interrupt_request_o = spif && modf;
					  else
					    begin
						   if ((!spie) && (sptie))
						      spi_interrupt_request_o = sptef;
							else
							  spi_interrupt_request_o = (spif || modf || sptef)
							end
					end
				end
		
	endmodule
		
			