/**
* @par Copyright (C): 2010-2019, Shenzhen Yahboom Tech
* @file         avoid_ultrasonic.c
* @author       Danny
* @version      V1.0
* @date         2017.08.16
* @brief        超声波避障实验
* @details
* @par History  见如下说明
*
*/
#include "STC12C5A60S2.H"
#include <intrins.h>           //包含nop等系统函数
#include <stdio.h>

//定义电机引脚
sbit Left_motor_go=P2^1;	   //左电机前进AIN2
sbit Left_motor_back=P2^2;	   //左电机后退AIN1
sbit Right_motor_go=P2^4;	   //右电机前进BIN2
sbit Right_motor_back=P2^3;	   //右电机后退BIN1
sbit Left_motor_pwm=P2^0;	   //左电机控速PWMA
sbit Right_motor_pwm=P2^5;	   //右电机控速PWMB

//按键引脚定义
sbit key = P2^7;

//超声波引脚定义
sbit EchoPin=P3^6;
sbit TrigPin=P3^7;

//由于这三个引脚默认高电平会导致点亮探照灯，所以程序中将引脚置低电平
sbit LED_R = P4^6;	//LED_R接在STC12C5A60S2的EA（P4^6）管脚
sbit LED_G = P4^5;  //LED_G接在STC12C5A60S2的ALE（P4^5）管脚
sbit LED_B = P4^4;	//LED_B接在STC12C5A60S2的PSEN（P4^4）管脚


//超声波距离
unsigned int distance ;
unsigned int count;

unsigned char pwm_val_left  =0;//变量定义
unsigned char pwm_val_right =0;

//速度调节变量 0-20,0最小,20最大
unsigned char push_val_left =15;//左电机占空比push_val_left/20
unsigned char push_val_right=15;//右电机占空比push_val_right/20 

bit Right_PWM_ON=1;	            //右电机PWM开关
bit Left_PWM_ON =1;			    //左电机PWM开关

/**
* Function       delay
* @author        Danny
* @date          2017.08.16
* @brief         延时函数
* @param         xms：延时时间（ms）
* @retval        void
* @par History   无
*/
void delay(unsigned int xms)				
{
    unsigned int i,j;
	for(i=xms;i>0;i--)		      
    for(j=900;j>0;j--);
}

/**
* Function       pwm_out_left_motor
* @author        Danny
* @date          2017.08.16
* @brief         左电机调速	,调节push_val_left的值改变电机转速,占空比
* @param         void
* @retval        void
* @par History   无
*/                                        
void pwm_out_left_motor(void)
{  
     if(Left_PWM_ON)
     {
          if(pwm_val_left<=push_val_left)
	      {	 
	          Left_motor_pwm =1; 
	      }
	      else 
	      {
	           Left_motor_pwm=0;
          }
          if(pwm_val_left>=20) //这里的20代表的是pwm为20ms即50hz
	      pwm_val_left=0;
     }
     else    
     {
          Left_motor_pwm=0;   //若未开启PWM则PWMA=0 左电机停止
     }
}

/**
* Function       pwm_out_right_motor
* @author        Danny
* @date          2017.08.16
* @brief         右电机调速	,调节pwm_val_right的值改变电机转速,占空比
* @param         void
* @retval        void
* @par History   无
*/  
void pwm_out_right_motor(void)
{ 
    if(Right_PWM_ON)
    { 
        if(pwm_val_right<=push_val_right)	
	    {
	        Right_motor_pwm=1; 							
        }
	    else 
	    {
	        Right_motor_pwm=0;
        }
	    if(pwm_val_right>=20) //这里的20代表的是pwm为20ms即50hz
	    pwm_val_right=0;
    }
    else    
    {
        Right_motor_pwm=0;	  //若未开启PWM则PWMB=0右电机停止
    }
}

/**
* Function       run
* @author        Danny
* @date          2017.08.16
* @brief         小车前进
* @param[in1]    left_speed:左轮速度
* @param[in2]    right_speed:右轮速度
* @param[out]    void
* @retval        void
* @par History   无
*/
void run(unsigned char left_speed,unsigned char right_speed)
{
  	//左电机前进
  	Left_motor_go = 1;     //左电机前进使能
  	Left_motor_back = 0;   //左电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-20）
  	push_val_left=left_speed;
	 
  	//右电机前进
  	Right_motor_go=1;      //右电机前进使能
  	Right_motor_back=0;    //右电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-20）
 	push_val_right=right_speed;
  
  	return;
}

/**
* Function       brake
* @author        Danny
* @date          2017.08.16
* @brief         小车刹车
* @param[in]     time
* @param[out]    void
* @retval        void
* @par History   无
*/
void brake(unsigned int time)
{
  	//左电机停止
  	Left_motor_go = 0;   //左电机前进禁止
  	Left_motor_back = 0; //左电机后退禁止
	 
  	//右电机停止
  	Right_motor_go=0;   //右电机前进禁止
  	Right_motor_back=0; //右电机后退禁止
 
  	//延时
  	delay(time * 100);
  	return;
}

/**
* Function       spin_left
* @author        Danny
* @date          2017.08.16
* @brief         小车原地左转 原地左转(左轮后退，右轮前进)
* @param[in1]    time:延时时间
* @param[out]    void
* @retval        void
* @par History   无
*/
void spin_left(unsigned int time)
{
  	//左电机后退
  	Left_motor_go = 0;     //左电机前进禁止
  	Left_motor_back = 1;   //左电机后退使能
  	//更新指定管脚的PWM值，更改可实现控速（0-20）
  	push_val_left=10;
	 
  	//右电机前进
  	Right_motor_go=1;     //右电机前进使能
  	Right_motor_back=0;   //右电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-20）
  	push_val_right=10;

  	delay(time);
  	return;
}

/**
* Function       spin_right
* @author        Danny
* @date          2017.08.16
* @brief         小车原地右转 原地右转(右轮后退，左轮前进)
* @param[in1]    time:延时时间
* @param[out]    void
* @retval        void
* @par History   无
*/
void spin_right(unsigned int time)
{
  	//左电机前进
  	Left_motor_go = 1;    //左电机前进使能
  	Left_motor_back = 0;  //左电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-20）
  	push_val_left=10;
	 
  	//右电机后退
 	Right_motor_go=0;     //右电机前进禁止
  	Right_motor_back=1;   //右电机后退使能
  	//更新指定管脚的PWM值，更改可实现控速（0-20）
  	push_val_right=10;

  	delay(time);
  	return;
}

/**
* Function       key_scan
* @author        Danny
* @date          2017.08.16
* @brief         按键检测(包含软件按键去抖)
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void key_scan(void)
{
  	while (key!=0);         //当按键没有被按下一直循环
  	while (key==0)          //当按键被按下时
  	{
    	delay(10);	        //延时10ms
    	if (key==0)         //第二次判断按键是否被按下
    	{    
      		delay(100);   
      		while (key==0); //判断按键是否被松开    
    	}    
  	}
}

/**
* Function       timer0
* @author        Danny
* @date          2017.08.16
* @brief         TIMER0中断服务子函数产生PWM信号,用于电机控速
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void timer0()interrupt 1  
{
     TH0=0XFC;	      //1Ms定时
	 TL0=0X66;
	 
	 pwm_val_left++;
	 pwm_val_right++;
	 pwm_out_left_motor();
	 pwm_out_right_motor();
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
     TH1=0XFC;	          //1000Us定时
	 TL1=0X66;
	 count++;
	
	if(count==18)
	{
	 	TR1=0;		      //禁止T1工作
	 	TH1=0XFC;	      //1000Us定时
	 	TL1=0X66;
	 	count =0;
	}	 
}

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
	TrigPin = 1;
   	Delay10us();
   	TrigPin = 0;
	Delay10us();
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
void measure_Distance()
{
	unsigned char l;
   	unsigned int h,y;
   
   	ultrasonic_trigger();
   	while(!EchoPin);	   //触发超声波测距后，等待电平变成高电平，计时开始
   	TR1 =1;
   	while(EchoPin);	   //超声波回波之后，等待电平变成低电平，计时结束
   	TR1=0;
   	l=TL1;
   	h=TH1;
   	y=(h<<8) +l;
   	y=y-0xfc66;		   //us部分
   	distance=y+1000*count;	//计算总时间，us部分+定时器计数的次数（每次1000us）
   	TL1=0x66;
   	TH1=0xfc;
   	distance= 0.017*distance;//换算公式：us/58=cm 即0.017*us=cm
   	TrigPin =0;				
   	count=0;
   
	return;
}

/**
* Function       main
* @author        Danny
* @date          2017.08.16
* @brief         先调用按键扫描函数，
*                超声波避障模式开启
* @param[in]     void
* @retval        void
* @par History   无
*/
void main()
{	

//由于这三个引脚默认高电平会导致点亮探照灯，所以程序中将引脚置低电平

    //设置P4口作为普通的IO口使用
	P4SW |= (1<<4);
	P4SW |= (1<<5);
	P4SW |= (1<<6);
	
	//设置P4口为强推挽输出模式
	P4M1 &= ~(1<<4); 
	P4M1 &= ~(1<<5);
	P4M1 &= ~(1<<6);

   	P4M0 |= (1<<4);
   	P4M0 |= (1<<5);
   	P4M0 |= (1<<6);

	LED_R=0;
	LED_G=0;   
	LED_B=0;


	TMOD|=0X01;  //定时器0工作方式1
    TH0=0XFC;    //1ms定时，装入初值
    TL0=0X66;
    TR0=1;		 //启动T0工作
    ET0=1;	  	 //允许T0中断

	TMOD|=0X10;	 //定时器1工作方式1
	TH1=0XFC;    //1ms定时，装入初值
    TL1=0X66;
    ET1=1;	     //允许T1中断
	EA =1;	     //开总中断 

	//初始化超声波管脚	
	TrigPin=0;

	//调用按键扫描函数
    key_scan(); 

	while(1)
	{
		measure_Distance();
	  	delay(100);
      	if (distance > 35)
      	{
        	run(10, 10);            //当距离障碍物较远时全速前进
      	}
      	else if (distance >= 25 && distance <= 35)
      	{
        	run(5, 5);            //当快靠近障碍物时慢速前进
      	}
      	else if (distance < 25)
      	{
       		spin_right(400);        //当靠近障碍物时原地右转大约90度
       		brake(1);

      		measure_Distance();     //再次测试判断前方距离
	  		delay(100);
      		if (distance >= 25)
      		{	  
       			run(5, 5);        //转弯后当前方距离大于25cm时前进
      		}
      		else if (distance < 25)
      		{ 
       			spin_left(800);     //转弯后前方距离小于25cm时向左原地转弯180度
       			brake(1);
       			measure_Distance(); //再次测试判断前方距离
	   			delay(100);
       			if (distance >= 25)
       			{
         			run(5, 5);     //转弯后当前方距离大于25cm时前进
       			}
				else if (distance < 25)
       			{
         			spin_left(400);  //转弯后前方距离小于25cm时向左原地转弯90度
         			brake(1);
       			}
     		}
   		}
	}
}
