#ifndef __MOTOR_H__
#define __MOTOR_H__



 
extern unsigned char pwm_val_left;//变量定义
extern unsigned char pwm_val_right;
extern unsigned char pwm_val_fan; //风扇
extern unsigned char push_val_fan;  //风扇电机占空比push_val_fan/255


extern unsigned char servocount;
extern unsigned char myangle;

extern unsigned int CarSpeedControl;


void pwm_out_left_motor(void);
void pwm_out_right_motor(void);
void run(unsigned int v_iCarSpeed);
void brake();
void left(unsigned int v_iCarSpeed);
void right(unsigned int v_iCarSpeed);
void spin_left(unsigned int v_iCarSpeed1, unsigned int v_iCarSpeed2);
void spin_right(unsigned int v_iCarSpeed1, unsigned int v_iCarSpeed2);
void back(unsigned int v_iCarSpeed);

void delay(unsigned int xms);
void servo_appointed_detection(int pos);
				


#endif