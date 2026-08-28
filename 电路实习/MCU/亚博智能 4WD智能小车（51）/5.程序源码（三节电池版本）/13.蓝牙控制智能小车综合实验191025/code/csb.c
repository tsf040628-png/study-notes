#include "csb.h"
#include "STC12C5A60S2.H"
#include <intrins.h>    //包含nop等系统函数
#include "motor.h"

//超声波引脚定义
sbit EchoPin=P3^6;
sbit TrigPin=P3^7;

//定义变量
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
		
	//TrigPin=0;
	
   	ultrasonic_trigger();  //调用超声波触发函数
   	while(!EchoPin);	   //触发超声波测距后，等待电平变成高电平，计时开始
   	TR1 = 1;			   //打开定时器1 
   	while(EchoPin);	       //超声波回波之后，等待电平变成低电平，计时结束
   	TR1=0;				   //关闭定时器1
   	l=TL1;
   	h=TH1;
   	y=(h*256) + l;
   	y=y-0xfc66;		        //us部分
   	distance = (y + 1000*g_csbcount);	//计算总时间，us部分+定时器计数的次数（每次1000us）
   	TL1=0x66;
   	TH1=0xfc;
   	distance = 0.017*distance;//换算公式： 340/2*time(s) =  0.017*us=cm		
   	g_csbcount=0;
   
	return distance;
}

/**
* Function       get_average_distance
* @author        Danny
* @date          2017.08.16
* @brief         超声波测量的平均距离
* @param         void
* @retval        void
* @par History   无
*/
unsigned int get_average_distance(void)
{
	unsigned short int i;
	unsigned int temp[5] = {0};	   //定义数组来存放数据
	unsigned int D_temp=0; 
	for(i = 0; i < 5; i++)
	{
		while(D_temp == 0)
		{
			D_temp = measure_Distance();	
		}
		temp[i] = D_temp;
		delay(1);
		D_temp = 0;		
	}
	D_temp = (temp[0] + temp[1]+temp[2]+temp[3]+temp[4])/5;	 //计算平均值

	return D_temp;
}
