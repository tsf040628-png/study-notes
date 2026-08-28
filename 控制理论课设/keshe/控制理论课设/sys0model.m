clc;
clear;

M = 1; m = 0.1; L = 0.5; g = 9.8;

A = [0 1 0 0;
     0 0 -m*g/M 0;
     0 0 0 1;
     0 0 ((M+m)*g)/(M*L) 0;]

B = [0; 1/M; 0; -1/(M*L)]

C = [1 0 0 0]
x0 = [0; 0; 0.1; 0;];
[num,den] = ss2tf(A,B,C,0,1);
sys = tf(num,den)