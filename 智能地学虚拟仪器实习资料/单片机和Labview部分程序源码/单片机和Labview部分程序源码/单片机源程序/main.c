#include <reg51.h>
#define mode 0x82
xdata unsigned char CTL _at_ 0x9003;//µØÖ·
unsigned char rcv_flag=0; //½ÓÊÕµ½Êı¾İ±êÖ¾ 1£º½ÓÊÕÍê³É 
unsigned char start=0; //Æô¶¯±êÖ¾ 1£º¿ªÆô 0£ºÍ£Ö¹
unsigned char out_mode=0; //Êä³öÄ£Ê½ 1£ºP1.0 ºÍ P1.1 Êä³ö»¥²¹²¨ĞÎ 0£º
//P1.0 Êä³ö·½²¨
unsigned char arry[3]=0; //´æ´¢½ÓÊÕµÄÊı¾İ
unsigned int num=0; //¶¨Ê±Æ÷ T0 ¼ÆÊı
unsigned char N=0;
unsigned char f=0;
int timeflag=0;
int hubuflag=0;
sbit Output0 = P1^0; //Êä³ö±äÁ¿
sbit Output1 = P1^1; //Êä³ö±äÁ¿
sbit p0_0=P2^0;
sbit p0_1=P2^1;
sbit p0_2=P2^2;
sbit p0_3=P2^3;
sbit p0_4=P2^4;
sbit p0_5=P2^5;
sbit p0_6=P2^6;
sbit p0_7=P2^7;
sbit p2=P2;
int i=0;

//ÖĞ¶Ï·şÎñ³ÌĞò interrupt 0 Ö¸Ã÷ÊÇÍâ²¿ÖĞ¶Ï 0 µÄÖĞ¶Ïº¯Êı
/*						  ------------------------------------
interrupt 0 Ö¸Ã÷ÊÇÍâ²¿ÖĞ¶Ï 0£»
interrupt 1 Ö¸Ã÷ÊÇ¶¨Ê±Æ÷ÖĞ¶Ï 0£»
interrupt 2 Ö¸Ã÷ÊÇÍâ²¿ÖĞ¶Ï 1£»
interrupt 3 Ö¸Ã÷ÊÇ¶¨Ê±Æ÷ÖĞ¶Ï 1£»
interrupt 4 Ö¸Ã÷ÊÇ´®ĞĞ¿ÚÖĞ¶Ï£»
*/
void sci_rcv(void) interrupt 4 using 1 //´®¿Ú½ÓÊÕÖĞ¶Ï
{
  if(RI==1) //½ÓÊÕÖĞ¶Ï±êÖ¾Î»ÖÃ 1
 {
   RI = 0; //½ÓÊÕÖĞ¶Ï±êÖ¾Î»ÇåÁ
	 arry[2]=arry[1];
	 arry[1]=arry[0];
   arry[0]= SBUF; //½ÓÊÕÊı¾İ
   if(arry[0]==120)
 {
	 if(arry[2]&0x01)
	 {p0_0=1;}
	 else 
	 { p0_0=0;}
	 if(arry[2]&0x02)
		 p0_1=1;
	 else 
		 p0_1=0;
	 if(arry[2]&0x04)
		 p0_2=1;
	 else 
		 p0_2=0;
	 if(arry[2]&0x08)
		 p0_3=1;
	 else 
		 p0_3=0;
	 if(arry[2]&0x10)
		 p0_4=1;
	 else 
		 p0_4=0;
	 if(arry[2]&0x20)
		 p0_5=1;
	 else 
		 p0_5=0;
	  if(arry[2]&0x40)
		 p0_6=1;
	 else 
		 p0_6=0;
	 if(arry[2]&0x80)
		 p0_7=1;
	 else 
		 p0_7=0;
  rcv_flag=1; //½ÓÊÕÍêÊı¾İ
  }
 } 
}
void time0(void) interrupt 1 //¶¨Ê±Æ÷ T0 ÖĞ¶Ï
{ 
     TH0=0xff; //1000us ¶¨Ê± 
     TL0=0xdb; 
	if(timeflag==0)
	{
		TH0=0xfe;
		TL0=0x1a;
	}
   num++; //¼ÆÊı
   if(num>=N) //¾­¹ı N Ö´ĞĞÒ»´Î
  {
     if(out_mode==0) //Êä³öÄ£Ê½ 0 Ê± 
	 {
        if(Output0==1) 
      {
       Output0=0; //µçÆ½·­×ª
      }
       else
          Output0=1; //µçÆ½·­×ª
      }
     if(out_mode==1) //Êä³öÄ£Ê½ 0 Ê± 
	 {
        unsigned char i=0; //ÑÓÊ±¼ÆÊı
       if(Output0==0) 
       {
           Output1=0;
           for (i=0; i<5; i++); //ÑÓÊ±
           Output0=1; //µçÆ½·­×ª
       }
       else
     {
          Output0=0; //µçÆ½·­×ª
           for (i=0; i<5; i++); //ÑÓÊ±
          Output1=1;
      }  
     }
     num=0; //¼ÆÊıÇåÁã
    } 
}
void init_T0() //¶¨Ê±Æ÷ T0 ³õÊ¼»¯
{
   TMOD|=0x01; //¹¤×÷·½Ê½ 1
   TH0=0xff; //1000us ¶¨Ê± (65536-1000)/256
   TL0=0xdb; // (65536-1000)%256 
   TR0=0; //¿ªÆô T0 ¶¨Ê±Æ÷
   ET0=0; //ÔÊĞí T0 ¶¨Ê±Æ÷ÖĞ¶Ï
   EA=1; //¿ªÆô×ÜÖĞ¶ÏÔÊĞí
}
void init_sci() 
{//´®¿
   SCON=0x50; //´®¿Ú¹¤×÷·½Ê½ 1
   TMOD|=0x20; //¶¨Ê±Æ÷ T1 ¹¤×÷·½Ê½ 2
   PCON=0x80; //µçÔ´¼Ä´æÆ÷ SMOD=1
   TL1=243; //bps=(2^SMOD/32)*fosc/[12*(256-TH1)]
   TH1=243; //bps=4800 fosc=12M
   TR1=1; //Æô¶¯¶¨Ê±Æ÷ 1
   EA=1; //´ò¿ª×ÜÖĞ¶Ï
   ES=1; //´ò¿ª´®¿ÚÖĞ¶Ï
}

void main()
{ 
  CTL = mode; //0x82
  init_sci(); //´®¿Ú³õÊ¼»¯
  init_T0(); //¶¨Ê±Æ÷ T0 ³õÊ¼»¯
  Output0=1; //P1.0 ³õÊ¼µçÆ½¸ß
  Output1=0; //P1.1 ³õÊ¼µçÆ½µÍ
	p0_0=0;
	p0_1=0;
	p0_2=0;
	p0_3=0;
	p0_4=0;
	p0_5=0;
	p0_6=0;
	p0_7=0;

  while(1)
  {
    if(rcv_flag==1) //½ÓÊÕµ½Êı¾İ½øĞĞ½âÎö
   {
	timeflag=1;
    if(arry[1]&0x80&&arry[2]&0x80) //×î¸ßÎ»Îª 1 ¿ªÆô
      start=1;
    else 
      start=0; //×î¸ßÎ»Îª 0 ¹Ø±Õ
    if(arry[1]&0x40&&arry[2]&0x40) //µÚ 7 Îª 1 Êä³öÄ£Ê½ 1
		{
			out_mode=0;
			hubuflag=0;
		}
    else
		{
      		out_mode=1; //µÚ 7 Îª 0 Êä³öÄ£Ê½ 0
	  		hubuflag=1;
		}
    arry[1]=arry[1]<<2; //
    arry[1]=arry[1]>>2; //ºó 6 ÎªÊı¾İÌáÈ¡
		
	arry[2]=arry[2]<<2; //
    arry[2]=arry[2]>>2; //ºó 6 ÎªÊı¾İÌáÈ¡
    if((arry[1]*64+arry[2])<45)
		{
			timeflag=0;;
			N=1000/(arry[1]*64+arry[2]);
		}
		else{
		N=10000/(arry[1]*64+arry[2]);
		}
    if(N==0) //N µÈÓÚ 0 Ê±Îª 1
       N=1;
    if(N>2000) //´óÓÚ 200 Ê±Îª 200 ×î´ó
       N=2000;
     rcv_flag=0; //Êı¾İ½âÎöÍê³ÉÇåÁã
    }

   if(start==1) //¿ªÆôÊ±
   { 
     TR0=1; //¿ªÆô T0 ¶¨Ê±Æ÷
     ET0=1; //ÔÊĞí T0 ¶¨Ê±Æ÷ÖĞ¶Ï
    }
   if(start==0)
   {
    TR0=0; //¹Ø±Õ T0 ¶¨Ê±Æ÷
    ET0=0; //¹Ø±Õ T0 ¶¨Ê±Æ÷ÖĞ¶Ï
    rcv_flag=0; //±êÖ¾Î»ÇåÁã
    N=0; //¼ÆÊıÇåÁã
   } 
  }
}