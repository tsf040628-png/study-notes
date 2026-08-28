 /**
* @par Copyright (C): 2010-2019, Shenzhen Yahboom Tech
* @file         servo_ultrasonic_avoid.c
* @author       Danny
* @version      V1.0
* @date         2017.08.16
* @brief        带舵机云台超声波避障
* @details
* @par History  见如下说明
*
*/
#include "STC12C5A60S2.H"
#include <intrins.h>   //包含nop等系统函数
#include <stdio.h>

#define ON  1       //使能LED
#define OFF 0       //禁止LED

//定义电机引脚
sbit Left_motor_go=P2^1;	   //左电机前进AIN2
sbit Left_motor_back=P2^2;	   //左电机后退AIN1
sbit Right_motor_go=P2^4;	   //右电机前进BIN2
sbit Right_motor_back=P2^3;	   //右电机后退BIN1
sbit Left_motor_pwm=P2^0;	   //左电机控速PWMA
sbit Right_motor_pwm=P2^5;	   //右电机控速PWMB

//定义RGB七彩灯引脚
sbit LED_R = P4^6;	//LED_R接在STC12C5A60S2的EA（P4^6）管脚
sbit LED_G = P4^5;  //LED_G接在STC12C5A60S2的ALE（P4^5）管脚
sbit LED_B = P4^4;	//LED_B接在STC12C5A60S2的PSEN（P4^4）管脚

//定义舵机引脚
sbit ServoPin=P0^5;
//灭火电机引脚设置
sbit OutfirePin = P0^0;
//蜂鸣器引脚定义
sbit buzzer = P2^7;


//按键引脚定义
sbit key = P2^7;

//定义角度值
int myangle = 0;

//超声波引脚定义
sbit EchoPin=P3^6;
sbit TrigPin=P3^7;

//超声波距离
unsigned int count;

//舵机计数值
unsigned int servocount;

unsigned char pwm_val_left  =0;//变量定义
unsigned char pwm_val_right =0;

//速度调节变量 0-200,0最小,200最大
unsigned char push_val_left =80;//左电机占空比push_val_left/200
unsigned char push_val_right=80;//右电机占空比push_val_right/200 

bit Right_PWM_ON=1;	             //右电机PWM开关
bit Left_PWM_ON =1;			     //左电机PWM开关

//红外避障引脚定义
sbit AvoidSensorLeft =  P1^6;    //定义左边避障的红外传感器引脚为IN7---P1.6
sbit AvoidSensorRight = P1^4;    //定义右边避障的红外传感器引脚为IN5---P1.4

unsigned char LeftSensorValue ;  //定义变量来保存红外传感器采集的数据大小
unsigned char RightSensorValue ;
char infrared_avoid_value[3] = {0};

//函数声明
void color_led(int v_iRed, int v_iGreen, int v_iBlue);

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
* Function       servo_appointed_detection
* @author        Danny
* @date          2017.08.16
* @brief         舵机旋转到指定角度
* @param[in]     pos：指定的角度
* @param[out]    void
* @retval        void
* @par History   无
*/
void servo_appointed_detection(int pos)
{
	int i = 0;
  	for (i = 0; i <= 15; i++) //产生PWM个数，等效延时以保证能转到响应角度
  	{
    	myangle = pos;          //模拟产生PWM
		delay(20);
 	}
}

/**
* Function       color_led
* @author        Danny
* @date          2017.08.16
* @brief         由R,G,B三色的不同组合形成7种不同的色彩
* @param[in1]    Red开关
* @param[in2]    Green开关
* @param[in3]    Blue开关
* @retval        void
* @par History   无
*/
void color_led(int v_iRed, int v_iGreen, int v_iBlue)
{
	//红色LED
  	v_iRed == ON ? (LED_R = 1): (LED_R = 0);
 
  	//绿色LED
  	v_iGreen == ON ? (LED_G = 1): (LED_G = 0);
  
  	//蓝色LED
  	v_iBlue == ON ? (LED_B = 1): (LED_B = 0);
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
          if(pwm_val_left>=200) //这里的200代表的是pwm为20ms即50hz
	      pwm_val_left=0;
     }
     else    
     {
          Left_motor_pwm=0;    //若未开启PWM则PWMA=0 左电机停止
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
	    if(pwm_val_right>=200) //这里的200代表的是pwm为20ms即50hz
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
  	Left_motor_go = 1;   //左电机前进使能
  	Left_motor_back = 0; //左电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-200）
  	push_val_left=left_speed;
	 
  	//右电机前进
  	Right_motor_go=1;   //右电机前进使能
  	Right_motor_back=0; //右电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-200）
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
  	Right_motor_go=0;    //右电机前进禁止
  	Right_motor_back=0;  //右电机后退禁止
 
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
  	//更新指定管脚的PWM值，更改可实现控速（0-200）
 	push_val_left=120;
	 
  	//右电机前进
  	Right_motor_go=1;     //右电机前进使能
  	Right_motor_back=0;   //右电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-200）
  	push_val_right=120;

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
  	//更新指定管脚的PWM值，更改可实现控速（0-200）
  	push_val_left=120;
	 
  	//右电机后退
  	Right_motor_go=0;    //右电机前进禁止
  	Right_motor_back=1;  //右电机后退使能
  	//更新指定管脚的PWM值，更改可实现控速（0-200）
  	push_val_right=120;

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
* @brief         TIMER0中断服务子函数产生PWM信号，用于电机控速和舵机控制角度
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void timer0() interrupt 1  
{
     int PulseWidth;			 //定义脉宽变量
     TH0=0XFF;	                 //100Us定时
	 TL0=0XA4;
	 servocount++;
	             	               
     PulseWidth = ((myangle*11)+500)/100 ;  //为了将0-180度转换为相应的脉宽值
     if(servocount == PulseWidth)
     {
    	ServoPin=0;                //将舵机接口电平置高
     }	           
     if(servocount == 190)		   //190为最终调试获得的一个最佳值
     {
    	servocount = 0;
        ServoPin=1;                //将舵机接口电平置低
     }
	 	 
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
     TH1=0XFC;	      //1000Us定时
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
void Delay10us()   //10us延时函数 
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
int measure_Distance()
{
	unsigned int distance;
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
   	distance=y+1000*count;  //计算总时间，us部分+定时器计数的次数（每次1000us）
   	TL1=0x66;
   	TH1=0xfc;
   	distance= 0.017*distance;//换算公式：us/58=cm 即0.017*us=cm
   	TrigPin =0;
   	count=0;
   
   	//printf("\rdistance is %d\n",distance);

   	return distance;
}

/**
* Function       servo_color_carstate
* @author        Danny
* @date          2017.08.16
* @brief         舵机转向超声波测距避障行驶,led根据车的状态显示相应的颜色
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void servo_color_carstate()
{
	//定义舵机位置变量和小车前方,左侧,右侧距离
    unsigned char iServoPos = 0;
    unsigned int LeftDistance = 0;    //左方距离值变量LeftDistance
    unsigned int RightDistance = 0;   //右方距离值变量RightDistance
    unsigned int FrontDistance = 0;   //前方距离值变量FrontDistance
    color_led(ON, OFF, OFF);          //开红灯
    brake(0);			                //避免突然停止,刹不住车
  
    //舵机旋转到0度,即右侧,测距
    servo_appointed_detection(0);
    delay(100);
    RightDistance = measure_Distance();//所测的右侧距离赋给变量RightDistance
    //printf("*********************************");
    //printf("rightdistance :%d\n",RightDistance);
 
    //舵机旋转到180度,即左侧,测距
    servo_appointed_detection(180);
    delay(100);
    LeftDistance = measure_Distance();//所测的左侧距离赋给变量LeftDistance
    //printf("---------------------------------");
    //printf("leftdistance :%d\n",LeftDistance);

    //舵机旋转到90度,即中间,测距
    servo_appointed_detection(90);
    delay(100);
    FrontDistance = measure_Distance();//所测前侧距离付给变量FrontDistance
    //printf("+++++++++++++++++++++++++++++++++");
    //printf("FrontDistance:%d\n",FrontDistance);
 	OutfirePin =0;
	buzzer =0;
	delay(1000);
	OutfirePin =1;
	buzzer =1;	
	
    if (LeftDistance < 30 && RightDistance < 30 && FrontDistance < 30  )
    {
    	//亮品红色,掉头
    	color_led(ON, OFF, ON);
    	spin_right(150);
    }
    else if ( LeftDistance >= RightDistance) //当发现左侧距离大于右侧，原地左转
    {
    	//亮蓝色
    	color_led(OFF, OFF, ON);
    	spin_left(34);
  	}
  	else if (LeftDistance < RightDistance ) //当发现右侧距离大于左侧，原地右转
  	{
    	//亮品红色,向右转
    	color_led(ON, OFF, ON);
    	spin_right(38);
	}
}

/**
* Function       main
* @author        Danny
* @date          2017.08.16
* @brief         先调用按键扫描函数，
*                带舵机云台的超声波避障模式开启
* @param[in]     void
* @retval        void
* @par History   无
*/
void main()
{
	unsigned int distance1;
    //定时器0控制车速
   	TMOD|=0X01;  //定时器0工作方式1
    TH0=0XFF;    //100us定时，装入初值
    TL0=0XA4;
    TR0=1;		 //启动T0工作
    ET0=1;		 //允许T0中断
	EA =1;	     //开总中断 

	//定时器1计算超声波echo脚高电平持续的时间
	TMOD|=0X10;
	TH1=0XFC;    //1000us定时，装入初值
    TL1=0X66;
    ET1=1;		 //允许T1中断

	//初始化超声波管脚	
	TrigPin=0;

    //舵机引脚初始化为高电平
  	ServoPin=1;
	OutfirePin =1;
	buzzer =1;
	
	//初始化舵机位置向前
    servo_appointed_detection(90);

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

	//调用按键扫描函数
    key_scan(); 
	buzzer =0;
	delay(500);
	buzzer =1;

    while(1)
	{
		delay(100);
        distance1= measure_Distance();//测量前方距离
        if (distance1 > 40  )         //障碍物距离大于40时，开启左右红外辅助避障
        {
       		//遇到障碍物,红外避障模块的指示灯亮,端口电平为0
       		//未遇到障碍物,红外避障模块的指示灯灭,端口电平为1
       		LeftSensorValue = AvoidSensorLeft;
       		RightSensorValue = AvoidSensorRight;

       		if (LeftSensorValue == 1 && RightSensorValue == 0)
      		{
        		spin_left(35); //右边探测到有障碍物，有信号返回，原地向左转
      		}
      		else if (RightSensorValue == 1 && LeftSensorValue == 0)
      		{
        		spin_right(40);//左边探测到有障碍物，有信号返回，原地向右转
      		}
      		else if (RightSensorValue == 0 && LeftSensorValue == 0)
      		{
        		spin_right(150);//当两侧均检测到障碍物时调用固定方向的避障(原地右转)
      		}
      		//距离大于40时前进,亮绿灯
      		run(90, 80);
      		color_led(OFF, ON, OFF);
		}
		else if ((distance1 >=20&& distance1 <= 40))
		{
        	//遇到障碍物,红外模块的指示灯亮,端口电平为LOW
       		//未遇到障碍物,红外避障模块的指示灯灭,端口电平为HIGH
       		LeftSensorValue = AvoidSensorLeft;
       		RightSensorValue = AvoidSensorRight;

       		if (LeftSensorValue == 1 && RightSensorValue == 0)
      		{
        		spin_left(35); //右边探测到有障碍物，有信号返回，原地向左转
      		}
      		else if (RightSensorValue == 1 && LeftSensorValue == 0)
      		{
        		spin_right(40);//左边探测到有障碍物，有信号返回，原地向右转
      		}
      		else if (RightSensorValue == 0 && LeftSensorValue == 0)
      		{
        		spin_right(150);//当两侧均检测到障碍物时调用固定方向的避障(原地右转)
      		}
      		//距离在30-40之间时慢速前进
      		run(56, 50);
		}
      	else if (  distance1 < 20  )//当距离小于30时调用舵机颜色控制程序
     	{
      		servo_color_carstate();
     	}
   	}
}

