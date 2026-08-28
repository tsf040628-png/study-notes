#include "motor.h"
#include "STC12C5A60S2.H"


unsigned char pwm_val_left  = 0;//变量定义
unsigned char pwm_val_right = 0;

//速度调节变量 0-255,0最小,255最大
unsigned char push_val_left  = 200;  //左电机占空比push_val_left/255
unsigned char push_val_right = 200;  //右电机占空比push_val_right/255

//灭火风扇调速
unsigned char pwm_val_fan  = 0;		//变量定义 
unsigned char push_val_fan  = 0;  //风扇电机占空比push_val_fan/255

bit Right_PWM_ON = 1;	             //右电机PWM开关
bit Left_PWM_ON = 1;			     //左电机PWM开关

//定义电机引脚
sbit Left_motor_go=P2^1;	         //左电机前进AIN2
sbit Left_motor_back=P2^2;	         //左电机后退AIN1
sbit Right_motor_go=P2^4;	         //右电机前进BIN2
sbit Right_motor_back=P2^3;	         // 右电机后退BIN1
sbit Left_motor_pwm=P2^0;	         //左电机控速PWMA
sbit Right_motor_pwm=P2^5;	         //右电机控速PWMB

//灭火电机引脚设置
sbit OutfirePin = P0^0;

//定义变量
unsigned char servocount=0;	   
unsigned char myangle = 90;
unsigned int CarSpeedControl = 100;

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
          if(pwm_val_left>=255) 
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
	    if(pwm_val_right>=255) //这里的20代表的是pwm为20ms即50hz
	    pwm_val_right=0;
    }
    else    
    {
        Right_motor_pwm=0;	  //若未开启PWM则PWMB=0右电机停止
    }
}

/**
* Function       pwm_out_left_motor
* @author        liusen
* @date          2017.12.26
* @brief         调节风扇速度
* @param         void
* @retval        void
* @par History   无
*/                                        
void pwm_out_fan_motor(void)
{  

      if(pwm_val_fan <= push_val_fan)
      {
          OutfirePin = 0; 
      }
      else 
      {
          OutfirePin = 1;
      }
      if(pwm_val_fan >= 255) 
      pwm_val_fan=0;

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
void run(unsigned int v_iCarSpeed)
{
	//左电机前进
  	Left_motor_go = 1;   //左电机前进使能
  	Left_motor_back = 0;   //左电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-255）
  	push_val_left=v_iCarSpeed;
	 
  	//右电机前进
  	Right_motor_go=1;   //右电机前进使能
  	Right_motor_back=0;  //右电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-255）
  	push_val_right=v_iCarSpeed;
  
  	return;
}

/**
* Function       brake
* @author        Danny
* @date          2017.08.16
* @brief         小车刹车
* @param[in]     void
* @param[out]    void
* @retval        void
* @par History   无
*/
void brake()
{
	//左电机停止
  	Left_motor_go = 0;   //左电机前进禁止
  	Left_motor_back = 0; //左电机后退禁止
	 
  	//右电机停止
  	Right_motor_go=0;   //右电机前进禁止
  	Right_motor_back=0;  //右电机后退禁止
 
  	return;
}

/**
* Function       left
* @author        Danny
* @date          2017.08.16
* @brief         小车左转 左转(左轮不动,右轮前进)
* @param[in1]    left_speed:左轮速度
* @param[in2]    right_speed:右轮速度
* @param[out]    void
* @retval        void
* @par History   无
*/
void left(unsigned int v_iCarSpeed)
{
	//左电机停止
  	Left_motor_go = 0;   //左电机前进禁止
  	Left_motor_back = 0;   //左电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-255）
  	push_val_left=0;
	 
  	//右电机前进
  	Right_motor_go=1;   //右电机前进使能
  	Right_motor_back=0;  //右电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-255）
  	push_val_right=v_iCarSpeed;
  
  	return;
}

/**
* Function       right
* @author        Danny
* @date          2017.08.16
* @brief         小车右转 右转(左轮前进,右轮不动)
* @param[in1]    left_speed:左轮速度
* @param[in2]    right_speed:右轮速度
* @param[out]    void
* @retval        void
* @par History   无
*/
void right(unsigned int v_iCarSpeed)
{
	//左电机前进
  	Left_motor_go = 1;   //左电机前进使能
  	Left_motor_back = 0;   //左电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-255）
  	push_val_left=v_iCarSpeed;
	 
  	//右电机停止
  	Right_motor_go=0;   //右电机前进禁止
  	Right_motor_back=0;  //右电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-255）
  	push_val_right=0;
  
  return;
}

/**
* Function       spin_left
* @author        Danny
* @date          2017.08.16
* @brief         小车原地左转 原地左转(左轮后退，右轮前进)
* @param[in1]    left_speed:左轮速度
* @param[in2]    right_speed:右轮速度
* @param[out]    void
* @retval        void
* @par History   无
*/
void spin_left(unsigned int v_iCarSpeed1, unsigned int v_iCarSpeed2)
{
	//左电机后退
  	Left_motor_go = 0;   //左电机前进禁止
  	Left_motor_back = 1;   //左电机后退使能
  	//更新指定管脚的PWM值，更改可实现控速（0-255）
  	push_val_left=v_iCarSpeed1;
	 
  	//右电机前进
  	Right_motor_go=1;   //右电机前进使能
  	Right_motor_back=0;  //右电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-255）
  	push_val_right=v_iCarSpeed2;
  
  	return;
}

/**
* Function       spin_right
* @author        Danny
* @date          2017.08.16
* @brief         小车原地右转 原地右转(右轮后退，左轮前进)
* @param[in1]    left_speed:左轮速度
* @param[in2]    right_speed:右轮速度
* @param[out]    void
* @retval        void
* @par History   无
*/
void spin_right(unsigned int v_iCarSpeed1, unsigned int v_iCarSpeed2)
{
	//左电机前进
  	Left_motor_go = 1;   //左电机前进使能
  	Left_motor_back = 0;  //左电机后退禁止
  	//更新指定管脚的PWM值，更改可实现控速（0-255）
  	push_val_left=v_iCarSpeed1;
	 
  	//右电机后退
  	Right_motor_go=0;   //右电机前进禁止
  	Right_motor_back=1;  //右电机后退使能
  	//更新指定管脚的PWM值，更改可实现控速（0-255）
  	push_val_right=v_iCarSpeed2;
  
  	return;
}

/**
* Function       back
* @author        Danny
* @date          2017.08.16
* @brief         小车后退 
* @param[in1]    left_speed:左轮速度
* @param[in2]    right_speed:右轮速度
* @param[out]    void
* @retval        void
* @par History   无
*/
void back(unsigned int v_iCarSpeed)
{
	//左电机后退
  	Left_motor_go = 0;   //左电机前进禁止
  	Left_motor_back = 1; //左电机后退使能
  	//更新指定管脚的PWM值，更改可实现控速（0-255）
  	push_val_left=v_iCarSpeed;
	 
  	//右电机后退
  	Right_motor_go=0;   //右电机前进禁止
  	Right_motor_back=1; //右电机后退使能(0-255）
  	push_val_right=v_iCarSpeed;
  
  	return;
}

/*舵机控制*/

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
  	for (i = 0; i <= 1; i++)    	//产生PWM个数，等效延时以保证能转到响应角度
  	{
    	myangle= pos; 				//模拟产生PWM
		//delay(20);
  	}
}
