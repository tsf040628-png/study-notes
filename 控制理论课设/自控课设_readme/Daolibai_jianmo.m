%% 2.2 系统建模——非线性系统的线性化、2.3 系统分析——绘制并比较响应曲线 
%车重M=1kg，球重m=0.1kg，杆长L=0.5m
%x1=z，x2=z'，x3=θ，x4=θ'
clc;clear;
%①非线性模型
syms x1 x2 x3 x4 u;
M = 1;
m = 0.1;
l = 0.5;
g = 10;
dx1 = x2;
dx2 = (u+m*l*x4^2*sin(x3)-m*g*sin(x3)*cos(x3))/(M+m-m*cos(x3)^2);
dx3 = x4;
dx4 = (-u*cos(x3)+(M+m)*g*sin(x3)-m*l*x4^2*sin(x3)*cos(x3))/((M+m)*l-m*l*cos(x3)^2);

%②手动线性化之后的模型
disp('手动线性化之后的系统为：');
A1=[0 1 0 0;
   0 0 -1 0;
   0 0 0 1;
   0 0 22 0]
B1=[0;1;0;-2]
C1=[1 0 0 0]
D1=[0]

%③在MATLAB中应用求偏导的方法将其线性化
disp('在MATLAB中应用求偏导的方法线性化得到的系统为：');
A2=[diff(dx1,x1),diff(dx1,x2),diff(dx1,x3),diff(dx1,x4);
    diff(dx2,x1),diff(dx2,x2),diff(dx2,x3),diff(dx2,x4);
    diff(dx3,x1),diff(dx3,x2),diff(dx3,x3),diff(dx3,x4);
    diff(dx4,x1),diff(dx4,x2),diff(dx4,x3),diff(dx4,x4);]
B2=[diff(dx1,u);diff(dx2,u);diff(dx3,u);diff(dx4,u)]
C2=C1
D2=D1
x1=0;x2=0;x3=0;x4=0;
A2=eval(A2)
B2=eval(B2)

%④利用linmod2函数完成线性化
disp('在MATLAB中应用linmod2工具箱线性化得到的系统为：');
[A3,B3,C3,D3]=linmod2('original')


%④求出传递函数
[num,den]=ss2tf(A1,B1,C1,D1); 
%分子多项式的系数矩阵NUM和分母多项式的系数向量DEN
sys=tf(num,den)

num=[0 0 1 0 -20];
den=[1 0 -22 0 0];
sys=tf(num,den)
%①传递函数，求根的方法（极点分布位置）
pzmap(sys)
r=roots(den) %对特征多项式求根 r
if max(r)<0
disp('系统稳定。')
elseif max(r)>0
disp('有极点位于右半平面，系统不稳定。')
else
disp('系统临界稳定。')
end
nyquist(sys)
Q= eye (size(A1,1) );
P= lyap(A1,Q) ;
det1 = det (P(1,1) );
det2 = det (P(1:2,1:2));
det3 = det (P);
Det=[detl; det2; det3];
if min (Det) >0
    '正定能量函数衰减，故系统稳定'
else
    '系统不稳定'
end
[Gm,Pm,Wcg,wcp]=margin(sys)
%%%%分析系统的能观性和能控性
%%%秩判据方法
n=size(A1,1);
Qc=ctrb(A1,B1);
Qo=obsv(A1,C1);
if rank(Qc)==n
   disp('该系统能控')
else
    disp('该系统不完全能控')
end
 
if rank(Qo)==n
    disp('该系统能观')
else
    disp('该系统不完全能观')
end

%%约旦标准型判定
[P,J]=jordan(A1);
inv(P)*A1*P; %验证变换矩阵Peig(A)
if   (inv(P)*B1~=[ ;0; ; ])&(inv(P)*B1~=[0; ; ;])&(inv(P)*B1~=[ ; ;0; ])&(inv(P)*B1~=[ ; ; ;0])
    '系统能控'
else
    '系统不能控'
end

%%%%1.4系统设计与验证
%%%设计控制策略，实现摆杆出现小偏差后复位
%%设计状态反馈控制器【SF】（C1)
%欠阻尼系统取超调量为0.1，ts=3s
syms zegma
solve(exp(-pi*zegma/((1-(zegma)^2)^(1/2)))==0.1,zegma)
zeg=(log(10)*((pi - log(10)*1i)*(- log(10) + pi*1i)*1i)^(1/2))/(pi^2*1i + log(10)^2*1i)
syms wn
solve(3.5/(zeg*wn)==3,wn)
wn=3940649673949184/1996744192451181
syms s
solve(s^2+2*zeg*wn*s+(wn)^2==0,s)
s1=- (2^(1/2)*51349265467411267^(1/2)*1i)/201326592 - 7/6
s2=(2^(1/2)*51349265467411267^(1/2)*1i)/201326592 - 7/6
P=[s1,s2,-5,-5]
K=acker(A1,B1,P)%计算状态反馈增益
K1=K-C1
eig(A1-B1*K)%求出全部特征值
P=[-5,-5,-5,-5];
G = acker(A1',C1',P)
G=G'
K1=K-C1
