`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 17.02.2026 11:26:58
// Design Name: 
// Module Name: SPI_top
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module SPI_top(
input PCLK,
input PRESET_n,
input [2:0]PADDR,
input PWRITE,
input PSEL,
input PENABLE,
input [7:0]PWDATA,
input miso,

output ss,
output sclk,
output spi_interrupt_request,
output mosi,
output [7:0]PRDATA,
output PREADY,
output PSLVERR

    );
wire [1:0]spi_mode;
wire [2:0]sppr,spr;
wire [7:0]data_miso,data_mosi;
wire [11:0]BaudRateDivisor;
wire mstr;
wire cpol;
wire cpha;
wire lsbfe;
wire spiswai;
wire send_data;
wire receive_data;
wire tip;
wire miso_receive_sclk;
wire miso_receive_sclk0;
wire mosi_send_sclk;
wire mosi_send_sclk0;

//baud rate generator block 1
SPI_BaudRateGenerator BG(PCLK,PRESET_n,spi_mode,spiswai,sppr,spr,cpol,cpha,ss,sclk,miso_receive_sclk,miso_receive_sclk0,mosi_send_sclk,mosi_send_sclk0,BaudRateDivisor);

//slave control select block 2
slave_control_select SS(PCLK,PRESET_n,mstr,spiswai,spi_mode,send_data,BaudRateDivisor,receive_data,ss,tip);

//APB slave interface block 3
APB_slave_interface ASI(PCLK,PRESET_n,PADDR,PWRITE,PSEL,PENABLE,PWDATA,ss,data_miso,receive_data,tip,PRDATA, mstr,cpol,cpha,lsbfe,spiswai,sppr,spr,spi_interrupt_request,PREADY,PSLVERR,send_data,data_mosi,spi_mode);

//shift register block 4
shift_register SR(PCLK,PRESET_n,ss,send_data,lsbfe,cpha,cpol,receive_data,data_mosi,miso,miso_receive_sclk,miso_receive_sclk0,mosi_send_sclk,mosi_send_sclk0,mosi,data_miso);
   
endmodule

