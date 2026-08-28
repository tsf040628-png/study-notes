/**
* @par Copyright (C): 2010-2019, Shenzhen Yahboom Tech
* @file         mode.c
* @author       liusen
* @version      V1.0
* @date         2017.10.18
* @brief        模式选择界面
* @details      
* @par History  见如下说明
*                 
* version:	liusen_20170717
*/

#include "mode.h"
#include "STC12C5A60S2.H"
#include <intrins.h> //	包含nop等系统函数
#include "motor.h"
#include "colorled.h"
#include "csb.h"
#include <stdio.h>
#include "uart.h"


//超声波引脚定义
sbit EchoPin=P3^6;
sbit TrigPin=P3^7;
//红外避障引脚定义
sbit AvoidSensorLeft =  P1^6;    //定义左边避障的红外传感器引脚为IN7---P1.6
sbit AvoidSensorRight = P1^4;    //定义右边避障的红外传感器引脚为IN5---P1.4
//寻光引脚定义
sbit LdrSensorLeft =  P1^7;    //定义左边光敏电阻引脚为IN8---P1.7
sbit LdrSensorRight = P1^5;    //定义右边光敏电阻引脚为IN6---P1.5
//红外跟随引脚定义
sbit FollowSensorLeft =  P1^6; //定义左边跟随的红外传感器引脚为IN7---P1.6
sbit FollowSensorRight = P1^4; //定义右边跟随的红外传感器引脚为IN5---P1.4


 //循迹红外引脚定义
//TrackSensorLeftPin1 TrackSensorLeftPin2 TrackSensorRightPin1 TrackSensorRightPin2
//      P1.1               P1.0                 P1.2                  P1.3
sbit TrackSensorLeftPin1  =  P1^1;   //定义左边第一个循迹红外传感器引脚为P1.1
sbit TrackSensorLeftPin2  =  P1^0;   //定义左边第二个循迹红外传感器引脚为P1.0
sbit TrackSensorRightPin1 =  P1^2;   //定义右边第一个循迹红外传感器引脚为P1.2
sbit TrackSensorRightPin2 =  P1^3;   //定义右边第二个循迹红外传感器引脚为P1.3

//巡线模式
/**
* Function       app_LineWalking
* @author        Danny
* @date          2017.08.16
* @brief         小车会根据黑线的轨迹，往相应的方向前进
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void app_LineWalking()
{
	//检测到黑线时循迹模块相应的指示灯亮，端口电平为0
   	//未检测到黑线时循迹模块相应的指示灯灭，端口电平为1
   	unsigned char TrackSensorLeftValue1  = TrackSensorLeftPin1;
   	unsigned char TrackSensorLeftValue2  = TrackSensorLeftPin2;
   	unsigned char TrackSensorRightValue1 = TrackSensorRightPin1;
   	unsigned char TrackSensorRightValue2 = TrackSensorRightPin2;

	//四路循迹引脚电平状态
	// 0 0 X 0
	// 1 0 X 0
	// 0 1 X 0
	//以上6种电平状态时小车原地右转，速度为20,延时80ms
	//处理右锐角和右直角的转动
	if ( (TrackSensorLeftValue1 == 0 || TrackSensorLeftValue2 == 0) &&  TrackSensorRightValue2 == 0)
	{
 		spin_right(150,150);
 		delay(80);
	}
	//四路循迹引脚电平状态
	// 0 X 0 0       
	// 0 X 0 1 
	// 0 X 1 0       
	//处理左锐角和左直角的转动
	else if ( TrackSensorLeftValue1 == 0 && (TrackSensorRightValue1 == 0 ||  TrackSensorRightValue2 == 0))
	{
 		spin_left(150,150);
 		delay(80);
	}
	// 0 X X X
	//最左边检测到
	else if ( TrackSensorLeftValue1 == 0)
	{
 		spin_left(120, 120);
 		//delay(10);
	}
	// X X X 0
	//最右边检测到
	else if ( TrackSensorRightValue2 == 0 )
	{
 		spin_right(110, 110);
 		//delay(10);
	}
	//四路循迹引脚电平状态
	// X 0 1 X
	//处理左小弯
	else if ( TrackSensorLeftValue2 == 0 && TrackSensorRightValue1 == 1)
	{
 		left(120);
	}
	//四路循迹引脚电平状态
	// X 1 0 X  
	//处理右小弯
	else if (TrackSensorLeftValue2 == 1 && TrackSensorRightValue1 == 0)
	{
 		right(120);
	}
	//四路循迹引脚电平状态
	// X 0 0 X
	//处理直线
	else if (TrackSensorLeftValue2 == 0 && TrackSensorRightValue1 == 0)
	{
 		run(130);
	}
	//当为1 1 1 1时小车保持上一个小车运行状态
}


//超声波避障模式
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
    unsigned int LeftDistance = 0;     //左方距离值变量LeftDistance
    unsigned int RightDistance = 0;    //右方距离值变量RightDistance
    unsigned int FrontDistance = 0;    //前方距离值变量FrontDistance

	//char str[10] = {0};
    color_led_pwm(255, 0, 0);          //开红灯
    brake();			               //避免突然停止,刹不住车
  
    //舵机旋转到0度,即右侧,测距
    servo_appointed_detection(0);
    delay(500);
    RightDistance = get_average_distance();//所测的右侧距离赋给变量RightDistance

  	//sprintf(str, "R:%d\n", RightDistance);
	//uart_send_string(str);

    //舵机旋转到180度,即左侧,测距
    servo_appointed_detection(180);
    delay(500);
    LeftDistance = get_average_distance();//所测的左侧距离赋给变量LeftDistance
  	
	//sprintf(str, "L:%d\n", LeftDistance);
	//uart_send_string(str);

    //舵机旋转到90度,即中间,测距
    servo_appointed_detection(90);
    delay(500);
    FrontDistance = get_average_distance();//所测前侧距离付给变量FrontDistance
	
	//sprintf(str, "F:%d\n", FrontDistance);
	//uart_send_string(str);

    if (LeftDistance < 25 && RightDistance < 25 && FrontDistance < 25  )
    {
    	//亮品红色,掉头
    	color_led_pwm(255, 0, 255);
    	spin_right(150,150);
		delay(400);
    }
    else if ( LeftDistance >= RightDistance) //当发现左侧距离大于右侧，原地左转
    {
    	//亮蓝色
    	color_led_pwm(0, 0, 255);
    	spin_left(150,150);
		delay(200);
  	}
  	else if (LeftDistance < RightDistance ) //当发现右侧距离大于左侧，原地右转
  	{
    	//亮青色,向右转
    	color_led_pwm(0, 255, 255);
    	spin_right(150,150);
		delay(200);
	}
}

/**
* Function       app_ultrasonic_mode
* @author        Danny
* @date          2017.08.16
* @brief         小车会根据周围障碍物的远近，而相应地改变前进的速度以及方向
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void app_ultrasonic_mode()
{
	unsigned char LeftSensorValue;
   	unsigned char RightSensorValue;
	//char str[10] = {0};
	unsigned int distance1 = get_average_distance();//测量前方距离
	int temp = 	distance1;

	//sprintf(str, "F1:%d\n", temp);
	//uart_send_string(str);

  	if (  distance1 < 25  )//当距离小于30时调用舵机颜色控制程序
 	{
  		servo_color_carstate();
 	}
	else if ((distance1 >= 25 && distance1 <= 35))
	{
    	//遇到障碍物,红外避障模块的指示灯亮,端口电平为LOW
   		//未遇到障碍物,红外避障模块的指示灯灭,端口电平为HIGH
   		LeftSensorValue = AvoidSensorLeft;
   		RightSensorValue = AvoidSensorRight;

   		if (LeftSensorValue == 1 && RightSensorValue == 0)
  		{
    		spin_left(150,150); //右边探测到有障碍物，有信号返回，原地向左转
  		}
  		else if (RightSensorValue == 1 && LeftSensorValue == 0)
  		{
    		spin_right(150,150);//左边探测到有障碍物，有信号返回，原地向右转
  		}
  		else if (RightSensorValue == 0 && LeftSensorValue == 0)
  		{
    		spin_right(150,150);//当两侧均检测到障碍物时调用固定方向的避障(原地右转)
  		}
  		//距离在30-40之间时慢速前进
  		run(100);
		color_led_pwm(255, 255, 0);
	}
	else if (distance1 > 35  )   //障碍物距离大于40时，开启左右红外辅助避障
    {
   		//遇到障碍物,红外避障模块的指示灯亮,端口电平为0
   		//未遇到障碍物,红外避障模块的指示灯灭,端口电平为1
   		LeftSensorValue = AvoidSensorLeft;
   		RightSensorValue = AvoidSensorRight;

   		if (LeftSensorValue == 1 && RightSensorValue == 0)
  		{
    		spin_left(150,150); //右边探测到有障碍物，有信号返回，原地向左转
			delay(100);
  		}
  		else if (RightSensorValue == 1 && LeftSensorValue == 0)
  		{
    		spin_right(150,150);//左边探测到有障碍物，有信号返回，原地向右转
			delay(100);
  		}
  		else if (RightSensorValue == 0 && LeftSensorValue == 0)
  		{
    		spin_right(150,150);//当两侧均检测到障碍物时调用固定方向的避障(原地右转)
			delay(200);
  		}
  		//距离大于40时前进,亮绿灯
  		run(180);
  		color_led_pwm(0, 255, 0);
	}
}

//七彩探照模式
/**
* Function       app_colorMode
* @author        Danny
* @date          2017.08.16
* @brief         LED各种不同的颜色轮询
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void app_colorMode()
{
	static unsigned char position = 0;
   	servo_appointed_detection(position); //舵机转到指定位置

	 //当转动在0-10度时,点亮一种颜色
	if(position <= 10)
	{
		color_led_pwm(255,0,0);
	}
	//当转动在10-20度时,点亮一种颜色
	else if(position <= 20)
	{
		color_led_pwm(0,255,0);	
	}
	//当转动在20-30度时,点亮一种颜色
	else if(position <= 30)
	{
		color_led_pwm(0,0,255);	
	}
	//当转动在30-40度时,点亮一种颜色
	else if(position <= 40)
	{
		color_led_pwm(255,255,0);	
	}
	//当转动在40-50度时,点亮一种颜色
	else if(position <= 50)
	{
		color_led_pwm(0,255,255);	
	}
	//当转动在50-60度时,点亮一种颜色
	else if(position <= 60)
	{
		color_led_pwm(255,0,255);	
	}
	//当转动在60-70度时,点亮一种颜色
	else if(position <= 70)
	{
		color_led_pwm(255,255,255);	
	}
	//当转动在70-80度时,点亮一种颜色
	else if(position <= 80)
	{
		color_led_pwm(125,255,0);	
	}
	//当转动在80-90度时,点亮一种颜色
 	else if(position <= 90)
	{
		color_led_pwm(125,255,0);	
	}
	//当转动在90-100度时,点亮一种颜色
	else if(position <= 100)
	{
		color_led_pwm(15,255,0);	
	}
	//当转动在100-110度时,点亮一种颜色
	else if(position <= 110)
	{
		color_led_pwm(58,255,58);	
	}
	//当转动在110-120度时,点亮一种颜色
	else if(position <= 120)
	{
		color_led_pwm(125,12,255);	
	}
	//当转动在120-130度时,点亮一种颜色
	else if(position <= 130)
	{
		color_led_pwm(10,255,0);	
	}
	//当转动在130-140度时,点亮一种颜色					   
	else if(position <= 140)
	{
		color_led_pwm(255,12,125);	
	}
	//当转动在140-150度时,点亮一种颜色
	else if(position <= 150)
	{
		color_led_pwm(125,125,255);	
	}
	//当转动在150-160度时,点亮一种颜色
	else if(position <= 160)
	{
		color_led_pwm(190,15,210);	
	}
	position += 10;

	if(position > 180)
	{
		position = 0;
	}
	delay(200);	
}

//寻光模式
/**
* Function       app_LightSeeking
* @author        Danny
* @date          2017.08.16
* @brief         当两路光敏电阻均检测到有光时，前进；当左侧检测到有光时，向左转；
*                当右侧检测到有光时，向右转；左右两侧均未检测到光线时，小车停止。
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void app_LightSeeking()
{
    //遇到光线,寻光模块的指示灯灭,端口电平为1
    //未遇光线,寻光模块的指示灯亮,端口电平为0
	unsigned char LdrSersorRightValue = LdrSensorRight;
	unsigned char LdrSersorLeftValue  = LdrSensorLeft;

	if (LdrSersorLeftValue == 1 && LdrSersorRightValue == 1)
	{
 	 	run(100);   //两侧均有光时信号为1，光敏电阻指示灯灭,小车前进                                   
 	}
 	else if (LdrSersorLeftValue == 1 && LdrSersorRightValue == 0)       
	{
  		left(100);  //左边探测到有光，有信号返回，向左转
 	}
	else if (LdrSersorRightValue == 1 && LdrSersorLeftValue == 0)       
	{
  		right(100); //右边探测到有光，有信号返回，向右转
	}
	else       
	{
  		brake();    //均无光，停止		  
	}
}

//红外跟随模式
/**
* Function       app_IRFollow.
* @author        Danny
* @date          2017.08.16
* @brief         当左边传感器检测到障碍物时小车向右转，当右边传感器检测到时小车向左转。
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void app_IRFollow()
{
	//遇到跟随物,红外跟随模块的指示灯亮,端口电平为0
	//未遇到跟随物,红外跟随模块的指示灯灭,端口电平为1
	unsigned char LeftSensorValue  = FollowSensorLeft;
	unsigned char RightSensorValue = FollowSensorRight;

	if (LeftSensorValue == 0 && RightSensorValue == 0)
	{
		run(120);        //当两侧均检测到跟随物时调用前进函数
	}
	else if (LeftSensorValue == 0 && RightSensorValue == 1)
	{
		spin_left(100, 100); //左边探测到有跟随物，有信号返回，原地向左转
	}
	else if (RightSensorValue == 0 && LeftSensorValue == 1)
	{
		spin_right(100, 100);//右边探测到有跟随物，有信号返回，原地向右转
	}
	else
	{
  		brake();//当两侧均未检测到跟随物时停止
	}
}