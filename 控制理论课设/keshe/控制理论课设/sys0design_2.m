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

x0 = [0; 0; 0.1; 0;];

[num,den] = ss2tf(A,B,C,0,1);
sys = tf(num,den);

p0 = eig(A)
M = ctrb(A, B)
N = obsv(A, C)

% %SF+位移跟踪
 if rank(M) == n
    disp('系统是完全可控的。');
     P = [-1,-2,-3,-4];
     K = acker(A,B,P)
 else
     disp('系统不完全可控。');
 end

%SF与带积分矫正的输出反馈
%超调量、过渡时间计算极点
Mp = 0.05;  
Tr = 2;  

% 阻尼比、自然频率
z = -log(Mp) / sqrt(pi^2 + (log(Mp))^2);
w = pi / (Tr * z);

% 计算极点
p1 = -z * w + 1i * w * sqrt(1 - z^2)
p2 = -z * w - 1i * w * sqrt(1 - z^2)

%构造增广矩阵
Az = [A,zeros(4,1);[-1,0,0,0,0]];

Bz = [B;0];

Cz = [1 0 0 0 0];

if rank(M) == n
    disp('系统是完全可控的。');
    P = [-1,-2,-3,p1,p2];
    K1 = acker(Az,Bz,P);
    K2 = K1(1,5);
    K1 = K1(1,1:4)
else
    disp('系统不完全可控。');
end
[num1,den1] = ss2tf(A-B*K1,B,C,0,1);
sys1  = tf(num1,den1);
%选做1
if rank(N) == n
    disp('系统是能观的');
    P1 = [-5 -7 -1 -4];
    G = (acker(A',C',P1))';
else
    disp('系统不完全能观');
end

%选做2

% LQR控制器：
% 选择Q和R矩阵
Q = diag([100, 10, 10, 0]);  % 状态加权矩阵，较大的Q值给状态更高的权重
R = 1;  % 控制输入加权矩阵

% 计算LQR控制器增益K
K_lqr = lqr(A, B, Q, R)


%PID见simlink
