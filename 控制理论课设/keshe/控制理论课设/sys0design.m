clc;
clear;

M = 1; m = 0.1; L = 0.5; g = 9.8;

A = [0 1 0 0;
     0 0 -m*g/M 0;
     0 0 0 1;
     0 0 ((M+m)*g)/(M*L) 0;];

B = [0; 1/M; 0; -1/(M*L)];

C = [1 0 0 0];

n = size(A, 1);

x0 = [0; 0; 0.4; 0;];

[num,den] = ss2tf(A,B,C,0,1);
sys = tf(num,den);

p0 = eig(A)
M = ctrb(A, B)
N = obsv(A, C)

%状态反馈SF
if rank(M) == n
    disp('系统是完全可控的。');
    p1 = [-1,-2,-3,-4];
    K1 = acker(A,B,p1)
    A1 = A - B*K1;
else
    disp('系统不完全可控。');
end

%基于状态观测器的状态反馈OSF
if rank(M) == n
    disp("系统是能控的");
    p2 = [-1 -2 -3 -4];
    K2 = acker(A,B,p2)
else
    disp('系统不完全能控');
end


if rank(N) == n
    disp('系统是能观的');
    p3 = [-6 -5 -3 -4];
    G2 = (acker(A',C',p3))'
else
    disp('系统不完全能观');
end
