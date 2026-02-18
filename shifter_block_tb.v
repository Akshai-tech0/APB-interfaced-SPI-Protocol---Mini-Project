module shift_reg_tb();
	reg pclk;
	reg prst;
	reg ss;
	reg send_data;
	reg lsbfe;
	reg cpha;
	reg cpol;
	reg miso_rec_sclk;
	reg miso_rec_sclk0;
	reg mosi_snd_sclk;
	reg mosi_snd_sclk0;
	reg [7:0]data_mosi;
	reg miso;
	reg receive_data;
	
	wire mosi;
	wire [7:0]data_miso;
	
	shift_reg DUT (pclk,prst,ss,send_data,lsbfe,cpha,cpol,miso_rec_sclk,miso_rec_sclk0,mosi_snd_sclk,mosi_snd_sclk0,data_mosi,miso,receive_data,mosi,data_miso);
	
	initial
		begin
			pclk= 1'b0;
			forever #5 pclk=~pclk;
		end
		
	task reset;
		begin
			@(negedge pclk)
			prst= 1'b0;
			@(negedge pclk)
			prst=1'b1;
		end
	endtask
	
	task initialize;
		begin
			pclk=1'b0;
			prst=1'b0;
			ss=1'b1;
			send_data=1'b0;
			lsbfe=1'b0;
			cpha=1'b0;
			cpol=1'b0;
			receive_data=1'b0;
			data_mosi=1'b0;
			miso=1'b0;
			miso_rec_sclk=1'b0;
			miso_rec_sclk0=1'b0;
			mosi_snd_sclk=1'b0;
			mosi_snd_sclk0=1'b0;
		end
	endtask
	
	task senddata(input [7:0]data, input lsb);
		begin
			send_data=1;
			data_mosi=data;
			lsbfe=lsb;
			#10;
			send_data=0;
		end
	endtask
	
	task trasnfer(input ss_active, input high,input low, input highs, input lows);
		begin
			ss=ss_active;
			miso_rec_sclk=high;
			miso_rec_sclk0=low;
			mosi_snd_sclk=highs;
			mosi_snd_sclk0=lows;
			#300;
		end
	endtask
	
	
	initial
		begin
			initialize;
			reset;
			senddata(8'hA5,1);
			receive_data=0;
			miso=1;
			cpol=1'b0;
			cpha=1'b1;
			transfer(0,1,0,1,0);
			receive_data=1;
		end
endmodule		
