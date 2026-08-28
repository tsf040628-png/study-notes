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

[num,den] = ss2tf(A,B,C,0,1);
sys = tf(num,den);
%% 稳定性分析
% 绘制极点图
 poles = pole(sys);
 disp('系统的极点:');
 disp(poles);
 figure;
% subplot(2,2,1);
 rlocus(sys);
 title('根轨迹图');
 grid on;

% 稳定性分析
% 李雅普诺夫第一法
Lambda = eig(A);
Lambda = real(Lambda)
disp('李一：')
if max(Lambda) < 0 
    disp('系统稳定')
else 
    disp('系统不稳定')
end

% 李雅普诺夫第二法
disp('李二：')

P = sdpvar(4,4,'symmetric');
Fcond = [P>=0,A'*P+P*A<=0];
ops = sdpsettings('verbose',0,'solver','sedumi');
diagnostics = solvesdp(Fcond,[],ops);
[m1,p] = checkset(Fcond);
tmin = min(m1);

if tmin > 0
   disp('系统稳定')
else 
   disp('系统不稳定')
end
%% 判断能控性和能观性
% 判断能控性
M = ctrb(A, B)
if rank(M) == n
    disp('系统是完全可控的。');
else
    disp('系统不完全可控。');
    disp(['可控性矩阵的秩: ', num2str(rank(M))]);
end

% 判断能观性
N = obsv(A, C)
if rank(N) == n
    disp('系统是完全可观的。');
else
    disp('系统不完全可观。');
    disp(['可观性矩阵的秩: ', num2str(rank(N))]);
end
% 使用 jordan 函数获取 A 的约旦标准型和变换矩阵
[VJ, AJ] = jordan(A);
 
% 变换矩阵 B
BJ = VJ \ B;  % 或使用 inv(VJ) * B，但 VJ \ B 更快且更稳定
 
% 变换矩阵 C
CJ = C * VJ;  % 变换 C 是左乘
 
% 显示结果
disp('A 的约旦标准型 AJ:');
disp(AJ);
disp('变换后的 B 矩阵 BJ:');
disp(BJ);
disp('变换后的 C 矩阵 CJ:');
disp(CJ);