#include "timer.h"
#include "STC12C5A60S2.H"
#include "colorled.h"
#include "motor.h"
#include "csb.h"


//定义舵机引脚
sbit ServoPin=P0^5;

/**
* Function       timer0_init
* @author        Danny
* @date          2017.08.16
* @brief         定时器0初始化，用于电机控速，舵机控制角度，pwm控制led
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void timer0_init()
{
	TMOD|=0X01;  //定时器T0工作方式1，定时器T1工作方式2
    TH0=0XFF;    //100us定时，装入初值
    TL0=0XA4;
	TR0=1;		 //启动T0工作
    ET0=1;		 //允许T0中断
	EA =1;	     //开总中断 
}

/**
* Function       timer1_init
* @author        Danny
* @date          2017.08.16
* @brief         定时器1初始化,主要用于超声波高电平的计时
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void timer1_init()
{
    //定时器1计算超声波echo脚高电平持续的时间
	TMOD|=0X10;
	TH1=0XFC;	      //1000Us定时
	TL1=0X66;
    ET1=1;		//允许T1中断
	EA =1;	    //开总中断 
}
/**
* Function       timer0
* @author        Danny
* @date          2017.08.16
* @brief         TIMER0控制电机pwm，控制舵机pwm,控制led
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void timer0() interrupt 1  
{
     int PulseWidth;  
     TH0=0XFF;   //100us定时，装入初值
     TL0=0XA4;
	 //控制舵机
     servocount++;
	 //控制pwmled
	 ledRnum++;
	 ledGnum++;
	 ledBnum++;
	 Update_ColorPWM();
	 //控制电机速度
	 pwm_val_left++;
	 pwm_val_right++;
	 pwm_out_left_motor();
	 pwm_out_right_motor();          //定义脉宽变量
	 //控制舵机
     PulseWidth = (myangle + 10) >> 3;// 除以8;//将角度转化为500-2480 的脉宽值
     if(servocount == PulseWidth)
     {
    	ServoPin = 0;                //将舵机接口电平置高
     }	           
     if(servocount == 170)
     {
    	servocount = 0;
        ServoPin = 1;                //将舵机接口电平置低
      }
 }

  /**
* Function       timer1
* @author        Danny
* @date          2017.08.16
* @brief         TIMER1中断服务子函数.
*                用于计算超声波高电平持续的时间
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void timer1() interrupt 3  
{
	TH1=0XFC;	      //1000Us定时
	TL1=0X66;
	g_csbcount++;
	
	if(g_csbcount==30)	  //这里的30定义相当于限制距离为5.1m
	{
	 	TR1=0;		      //禁止T1工作
	 	TH1=0XFC;	      //1000Us定时
	 	TL1=0X66;
	 	g_csbcount =0;
	}	 
}