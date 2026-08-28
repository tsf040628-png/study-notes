%取动态系统模型为y(k)+0.5y(k-1)-0.2y(k-2)=1.2u(k-1)+0.3u(k-2)+e(k)-e(k-1)+0.8e(k-2)
%M序列作为输入
clc
clear all;
w=200;%N,数据长度
observe=[];
total=100000;
z1=1;z2=1;z3=1;z4=0;
z=[];
y=[];
G=zeros(1,6);
Q=zeros(6,6);
noise = cell2mat(struct2cell(load('new_noise.mat')));
for i=1:total
    x1=xor(z3,z4);
    x2=z1;
    x3=z2;
    x4=z3;
    z=[z,z4];
    if z(i)>0.5
        u(i)=-3;
    else
        u(i)=3;
    end
    z1=x1;z2=x2;z3=x3;z4=x4;
end
%输出序列获取
y(1)=1;y(2)=2;
for k=3:total
    y(k) = -0.5*y(k-1)+0.2*y(k-2)+1.2*u(k-1)+0.3*u(k-2)+ noise(k) - noise(k-1)+ 0.8*noise(k-2);
end
%最小二乘获取样本系数矩阵
H=[-y(2) -y(1) u(2) u(1);
   -y(3) -y(2) u(3) u(2);
   -y(4) -y(3) u(4) u(3);
   -y(5) -y(4) u(5) u(4);
   -y(6) -y(5) u(6) u(5);
   -y(7) -y(6) u(7) u(6);
   -y(8) -y(7) u(8) u(7);
   -y(9) -y(8) u(9) u(8);
   -y(10) -y(9) u(10) u(9);
   -y(11) -y(10) u(11) u(10);
   -y(12) -y(11) u(12) u(11);
   -y(13) -y(12) u(13) u(12);
   -y(14) -y(13) u(14) u(13);
   -y(15) -y(14) u(15) u(14);];
Y=[y(3);y(4);y(5);y(6);y(7);y(8);y(9);y(10);y(11);y(12);y(13);y(14);y(15);y(16);];
c=inv(H'*H)*H'*Y;
a1=c(1);
a2=c(2);
b1=c(3);
b2=c(4);
d1=-0.95;
d2=0.78;


seita=[5,5,5,5,d1,d2];
observe=[observe,seita];
%v(k)=y(k)+0.5y(k-1)-0.2y(k-2)-1.2u(k-1)-0.3u(k-2)+e(k-1)-0.8e(k-2)
%设误差参量假设为-0.5、0.5，所以可得
noise1(1)=0;noise1(2)=0;
D_noise_seita=[];
D_noise_a1=[0;0];D_noise_a2=[0;0];D_noise_b1=[0;0];D_noise_b2=[0;0];D_noise_d1=[0;0];D_noise_d2=[0;0];
for j=1:80
    for k=3+w*(j-1):w*j+2
         %获取v（k）
         noise1(k) = y(k)+ seita(1) *y(k-1)+seita(2)*y(k-2)-seita(3)*u(k-1)-seita(4)*u(k-2)-seita(5)*noise1(k-1)-seita(6)*noise1(k-2);
         
         %获取Dv(k) 
         %对a1求
         da1=y(k-1)-d1*D_noise_a1(k-1)-d2*D_noise_a1(k-2);
         D_noise_a1=[D_noise_a1;da1];
         da2=y(k-2)-d1*D_noise_a2(k-1)-d2*D_noise_a2(k-2);
         D_noise_a2=[D_noise_a2;da2];

         db1=-u(k-1)-d1*D_noise_b1(k-1)-d2*D_noise_b1(k-2);
         D_noise_b1=[D_noise_b1;db1];
         db2=-u(k-2)-d1*D_noise_b2(k-1)-d2*D_noise_b2(k-2);
         D_noise_b2=[D_noise_b2;db2];

         dd1=-noise1(k-1)-d1*D_noise_d1(k-1)-d2*D_noise_d1(k-2);
         D_noise_d1=[D_noise_d1;dd1];
         dd2=-noise1(k-2)-d1*D_noise_d2(k-1)-d2*D_noise_d2(k-2);
         D_noise_d2=[D_noise_d2;dd2];

         D_noise_seita=[D_noise_a1,D_noise_a2,D_noise_b1,D_noise_b2,D_noise_d1,D_noise_d2];
    end
    %计算梯度矩阵
    for l=3+w*(j-1):w*j+2
        G=G+noise1(l)*D_noise_seita(l,:);
    end
    %计算hessian矩阵
    for q=3+w*(j-1):w*j+2
        Q=Q+(D_noise_seita(q,:)'*D_noise_seita(q,:));
    end
    %更新参数值
    temp=seita;
    seita=seita-(inv(Q)*G')';

    observe=[observe;seita];
    if norm(seita-temp,'fro') < 0.03
        break;
    end
    Q=0;
    G=0;
end
hold on;
plot(observe(:,1))
plot(observe(:,2))
plot(observe(:,3))
plot(observe(:,4))
plot(observe(:,5))
plot(observe(:,6))
legend('a1','a2','b1','b2','d1','d2');