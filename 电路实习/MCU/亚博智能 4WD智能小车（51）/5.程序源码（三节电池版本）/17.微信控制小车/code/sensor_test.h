#ifndef __SENSOR_TEST_H__
#define __SENSOR_TEST_H__

extern char infrared_track_value[5];		  
extern char infrared_avoid_value[3];
extern char LDR_value[3];


void track_test();
void infrared_avoid_test();
void follow_light_test();
int measure_Distance();
void ultrasonic_trigger();
void Delay10us()  ;

#endif