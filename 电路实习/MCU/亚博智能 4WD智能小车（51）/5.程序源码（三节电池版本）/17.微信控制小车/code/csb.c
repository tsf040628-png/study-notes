#include "csb.h"
#include "STC12C5A60S2.H"
#include <intrins.h> //	包含nop等系统函数

//超声波引脚定义
sbit EchoPin=P3^6;
sbit TrigPin=P3^7;

//超声波定时计数变量
unsigned int g_csbcount = 0;

/**
* Function       Delay10us
* @author        Danny
* @date          2017.08.16
* @brief         延时函数
* @param         i：延时时间（us）
* @retval        void
* @par History   无
*/
 void Delay10us()   //10us延时函数 触发超声波测距时使用
{ 
	unsigned char i = 5;
    while(i--)
	{
    	_nop_(); 
    	_nop_(); 
    	_nop_(); 
    	_nop_(); 
	}
} 

/**
* Function       ultrasonic_trigger
* @author        Danny
* @date          2017.08.16
* @brief         超声波触发函数
* @param         void
* @retval        void
* @par History   无
*/
void ultrasonic_trigger()
{		
	TrigPin = 0;
	Delay10us();
	TrigPin = 1;
   	Delay10us();
   	TrigPin = 0;
}

/**
* Function       measure_Distance
* @author        Danny
* @date          2017.08.16
* @brief         超声波测距函数
* @param         void
* @retval        void
* @par History   无
*/
unsigned int measure_Distance()
{
	  unsigned int l = 0; 
   	unsigned int h = 0,y = 0;
   	unsigned int distance;

   	ultrasonic_trigger();
   	while(!EchoPin);	   //触发超声波测距后，等待电平变成高电平，计时开始
   	TR1 =1;
   	while(EchoPin);	      //超声波回波之后，等待电平变成低电平，计时结束
   	TR1=0;
   	l=TL1;
   	h=TH1;
   	y=(h*256) + l;		  //h向左移动8位其实就是相当于是乘以2的8次方
   	y=y-0xfc66;		      //us部分
   	distance = (y + 1000*g_csbcount);	//计算总时间，us部分+定时器计数的次数（每次1000us）
   	TL1=0x66;
   	TH1=0xfc;
   	distance = 0.017*distance;//换算公式： 340/2*time(s) =  0.017*us=cm
	//超声波计时变量归零		
   	g_csbcount=0;
   
	return distance;
}