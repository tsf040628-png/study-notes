#ifndef __MOTOR_H__
#define __MOTOR_H__



 
extern unsigned char pwm_val_left;//变量定义
extern unsigned char pwm_val_right;

extern unsigned char servocount;
extern unsigned char myangle;

extern unsigned int CarSpeedControl;


void pwm_out_left_motor(void);
void pwm_out_right_motor(void);
void run();
void brake();
void left();
void right();
void spin_left();
void spin_right();
void back();

void delay(unsigned int xms);
void servo_appointed_detection(int pos);
				


#endif