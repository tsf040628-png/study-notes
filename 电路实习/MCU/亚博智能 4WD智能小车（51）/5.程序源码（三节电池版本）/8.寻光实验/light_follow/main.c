/**
* @par Copyright (C): 2010-2019, Shenzhen Yahboom Tech
* @file         light_follow.c
* @author       Danny
* @version      V1.0
* @date         2017.08.16
* @brief        寻光行走实验
* @details
* @par History  见如下说明
*/
#include "STC12C5A60S2.H"

//定义电机引脚
sbit Left_motor_go=P2^1;	   //左电机前进AIN2
sbit Left_motor_back=P2^2;	   //左电机后退AIN1
sbit Right_motor_go=P2^4;	   //右电机前进BIN2
sbit Right_motor_back=P2^3;	   //右电机后退BIN1
sbit Left_motor_pwm=P2^0;	   //左电机控速PWMA
sbit Right_motor_pwm=P2^5;	   //右电机控速PWMB

//寻光引脚定义
sbit LdrSensorLeft =  P1^7;    //定义左边光敏电阻引脚为IN8---P1.7
sbit LdrSensorRight = P1^5;    //定义右边光敏电阻引脚为IN6---P1.5

//按键引脚定义
sbit key = P2^7;

//由于这三个引脚默认高电平会导致点亮探照灯，所以程序中将引脚置低电平
sbit LED_R = P4^6;	//LED_R接在STC12C5A60S2的EA（P4^6）管脚
sbit LED_G = P4^5;  //LED_G接在STC12C5A60S2的ALE（P4^5）管脚
sbit LED_B = P4^4;	//LED_B接在STC12C5A60S2的PSEN（P4^4）管脚

unsigned char pwm_val_left  =0;//变量定义
unsigned char pwm_val_right =0;

//速度调节变量 0-20,0最小,20最大
unsigned char push_val_left =5;//左电机占空比push_val_left/20 
unsigned char push_val_right=5;//右电机占空比push_val_right/20 

bit Right_PWM_ON=1;	           //右电机PWM开关
bit Left_PWM_ON =1;			   //左电机PWM开关

//定义变量来保存光敏电阻采集的数据大小
unsigned char LdrSersorLeftValue ;
unsigned char LdrSersorRightValue ;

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
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void run()
{
  	//左电机前进
  	Left_motor_go = 1;     //左电机前进使能
  	Left_motor_back = 0;   //左电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-20）
  	push_val_left=10;
	 
  	//右电机前进
  	Right_motor_go=1;     //右电机前进使能
  	Right_motor_back=0;   //右电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-20）
  	push_val_right=10;
  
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
  	Right_motor_go=0;    //右电机前进禁止
  	Right_motor_back=0;  //右电机后退禁止
 
  	//延时
  	delay(time * 100);
  	return;
}

/**
* Function       left
* @author        Danny
* @date          2017.08.16
* @brief         小车左转 左转(左轮不动,右轮前进)
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void left()
{
  	//左电机停止
  	Left_motor_go = 0;     //左电机前进禁止
  	Left_motor_back = 0;   //左电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-20）
  	push_val_left=0;
	 
  	//右电机前进
  	Right_motor_go=1;     //右电机前进使能
  	Right_motor_back=0;   //右电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-20）
  	push_val_right=12;
  
  	return;
}

/**
* Function       right
* @author        Danny
* @date          2017.08.16
* @brief         小车右转 右转(左轮前进,右轮不动)
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void right()
{
  	//左电机前进
  	Left_motor_go = 1;     //左电机前进使能
  	Left_motor_back = 0;   //左电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-20）
  	push_val_left=12;
	 
  	//右电机停止
  	Right_motor_go=0;     //右电机前进禁止
  	Right_motor_back=0;   //右电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-20）
  	push_val_right=0;
  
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
	while (key!=0);       //当按键没有被按下一直循环
	while (key==0)        //当按键被按下时
	{
    	delay(10);	        //延时10ms
    	if (key==0)         //第二次判断按键是否被按下
    	{    
      		delay(100);   
      		while (key==0);   //判断按键是否被松开    
    	}    
  	}
}

/**
* Function       timer0
* @author        Danny
* @date          2017.08.16
* @brief         TIMER0中断服务子函数产生PWM信号，用于电机控速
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
* Function       main
* @author        Danny
* @date          2017.08.16
* @brief         先调用按键扫描函数，接着寻光行走模式开启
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


    P2=0XC0;    //关电机	
	TMOD=0X01;  //定时器工作方式1
    TH0=0XFC;   //1ms定时，装入初值
    TL0=0X66;
    TR0=1;		//启动T0工作
    ET0=1;		//允许T0中断
	EA =1;	    //开总中断  
   
    //调用按键扫描函数
    key_scan(); 
  
    while(1)
    {
    	//遇到光线,寻光模块的指示灯灭,端口电平为1
    	//未遇光线,寻光模块的指示灯亮,端口电平为0
    	LdrSersorRightValue = LdrSensorRight;
    	LdrSersorLeftValue  = LdrSensorLeft;

    	if (LdrSersorLeftValue == 1 && LdrSersorRightValue == 1)
    	{
     	 	run();   //两侧均有光时信号为1，光敏电阻指示灯灭,小车前进                                   
     	}
     	else if (LdrSersorLeftValue == 1 && LdrSersorRightValue == 0)       
    	{
      		left();  //左边探测到有光，有信号返回，向左转
     	}
    	else if (LdrSersorRightValue == 1 && LdrSersorLeftValue == 0)       
    	{
      		right(); //右边探测到有光，有信号返回，向右转
    	}
    	else       
    	{
      		brake(0);//均无光，停止		  
    	}
	}
}
