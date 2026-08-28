#include "reg51.h"
#define mode 0x82
xdata unsigned char CTL    _at_ 0x9003;
xdata unsigned char PA     _at_ 0x9000;
xdata unsigned char CS0809 _at_ 0x8000;
xdata unsigned char CS0832 _at_ 0xa000;

unsigned char date=0; 
unsigned char rcv_flag=0;  //接收数据
unsigned int N=0;
unsigned char arry[1]=0;
unsigned char it_flag=0;
sbit p0_0=P2^0;
sbit p0_1=P2^1;
sbit p0_2=P2^2;
sbit p0_3=P2^3;
sbit p0_4=P2^4;
sbit p0_5=P2^5;
sbit p0_6=P2^6;
sbit p0_7=P2^7;
unsigned char Read0809()
{
  unsigned char i;
  CS0809 = 0;                //  A/D
  for (i=0; i<0x20; i++) ;   // 延时 > 100us
  return(CS0809);            // 
}

void ser_int (void) interrupt 4 using 1
{
    if(RI==1)                    //TI??????
    {
        RI = 0;                    //??RI??????
        arry[0]= SBUF;     
				rcv_flag=1;
			}				
}


void time0(void) interrupt 1
{   it_flag=1;
	   TH0=0xD8; //150us定时   (65536-1000)/256
	   TL0=0xEF;    //   (65536-1000)%256      
	  
}

void init_T0()
{
	 TMOD|=0x01;
   TH0=0xD8; //1000us定时   (65536-1000)/256
	 TL0=0xEF;    //   (65536-1000)%256               
	 TR0=1;        //开启T0定时器
   ET0=1;         //允许T0定时器中断
   EA=1;           //开启总中断允许
}

void init_sci()
{
 CTL = mode;
 SCON=0x50;
 TMOD|=0x20;
 PCON=0x80;
 TL1=243;
 TH1=243;
 TR1=1;
 EA=1;
 ES=1;
}
void main()
{ 
	init_sci();
	init_T0();
	rcv_flag=1;
while(1)
{
if(rcv_flag==1)
{
	if(it_flag==1)
	{ 
	  date= Read0809();
	  PA = date;
			 if(date&0x01)
	 {p0_0=1;}
	 else 
	 { p0_0=0;}
	 if(date&0x02)
		 p0_1=1;
	 else 
		 p0_1=0;
	 if(date&0x04)
		 p0_2=1;
	 else 
		 p0_2=0;
	 if(date&0x08)
		 p0_3=1;
	 else 
		 p0_3=0;
	 if(date&0x10)
		 p0_4=1;
	 else 
		 p0_4=0;
	 if(date&0x20)
		 p0_5=1;
	 else 
		 p0_5=0;
	  if(date&0x40)
		 p0_6=1;
	 else 
		 p0_6=0;
	 if(date&0x80)
		 p0_7=1;
	 else 
		 p0_7=0;
		TI=0;
	  SBUF=date;
    it_flag=0;
  }
	
}


}
}