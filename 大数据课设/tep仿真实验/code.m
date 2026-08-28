%% 载入simout、simout1和simout_err

% save('simout.mat','simout');
load("simout.mat");
% save('simout1.mat','simout');
load("simout1.mat");
% save('simout_err1.mat','simout_err1');
load("simout_err1.mat");
% save('simout_err2.mat','simout_err2');
load("simout_err2.mat");
% save('simout_err3.mat','simout_err3');
load("simout_err3.mat");
% save('simout_err4.mat','simout_err4');
load("simout_err4.mat");
% save('simout_err5.mat','simout_err5');
load("simout_err5.mat");

i=1;
A_Feed = simout(:,1);

%% 任务一：
%% 最初数据可视化，观察数据分布，以及数据质量问题

%原始数据plot，数据的时序特征
subplot(2,2,1);
plot(A_Feed);
title('A Feed(时序特征)');

%直方图，数据在不同取值的分布情况
subplot(2,2,2);
histogram(A_Feed);
title('A Feed(直方图)');

%箱线图，检测离群点
subplot(2,2,3);
boxplot(A_Feed,0,'.',1);
title('A Feed(箱线图)');

%填充区二维绘图，观察缺失值
subplot(2,2,4);
area(A_Feed);
title('A Feed(填充区二维绘图)');

%% 根据可视化结果，对数据进行相应操作

%缺失值填补 F = fillmissing(A,'constant',v)
%离群点B = filloutliers(A,fillmethod)
%mean std abs find 3

%噪声处理：小波去噪和平滑去噪
%小波去噪
A_Feed_Wide = wdenoise(A_Feed);
% A_feed_Wdel = wden(A_Feed,'heursure','h','one',4,'sym8');
figure
subplot(2,1,1);
plot(A_Feed);
title('原始信号')
subplot(2,1,2);
plot(A_Feed_Wide);
title('小波去噪')
% subplot(3,1,3);
% plot(A_Feed_Wide);
% title('小波去噪')

% smoothdata 对含噪数据进行平滑处理
%B = smoothdata(A_Feed,method) 移动平均值
%窗口宽度对去噪效果的影响：
% 过小：去噪效果不明显
% 过大：存在过拟合情况，没有展示出来可以展示的数据趋势特征
A_Feed_Smooth = smoothdata(A_Feed);
A_Feed_Smooth_3 = smoothdata(A_Feed,'movmean',3);
A_Feed_Smooth_30 = smoothdata(A_Feed,'movmean',30);
A_Feed_Smooth_60 = smoothdata(A_Feed,'movmean',60);
figure
subplot(4,1,1);
plot(A_Feed);
title('原始信号')
subplot(4,1,2);
plot(A_Feed_Smooth_3);
title('平滑去噪（窗口宽度为3）')
subplot(4,1,3);
plot(A_Feed_Smooth_30);
title('平滑去噪（窗口宽度为30）')
subplot(4,1,4);
plot(A_Feed_Smooth_60);
title('平滑去噪（窗口宽度为60）')

%对比效果
figure
subplot(3,1,1);
plot(A_Feed);
title('原始数据')
subplot(3,1,2);
plot(A_Feed_Wide);
title('小波去噪')
subplot(3,1,3);
plot(A_Feed_Smooth_30);
title('平滑去噪')

%% wavedec 小波变换/A_Feed
%用小波函数对数据进行分解，通过剔除频段以及小波重构来实现去噪效果
%将数据进行三层分解，分为低频中频和高频数据
[cl,ll] = wavedec(A_Feed,3,'db3');
approxl = appcoef(cl,ll,'db3');
[cdd1,cdd2,cdd3] = detcoef(cl,ll,[1 2 3]);

figure
subplot(4,1,1);
plot(approxl);
title('小波变换输出变量详情')
subplot(4,1,2);
plot(cdd3);
title('三层分解小波变换输出变量')
subplot(4,1,3);
plot(cdd2);
title('二层分解小波变换输出变量')
subplot(4,1,4);
plot(cdd1);
title('一层分解小波变换输出变量')

%% waredec 小波变换/A_Feed_Wde
%后对小波变换进行重构
[cl,ll] = wavedec(A_Feed,3,'db3');
approxl = appcoef(cl,ll,'db3');
[cdd1,cdd2,cdd3] = detcoef(cl,ll,[1 2 3]);

cdd2_zero = zeros(size(cdd1));
cl_zero = [approxl;cdd3;cdd2_zero;cdd1];
A_Feed_Rec = waverec(cl_zero,ll,'db3');

figure
subplot(2,1,1);
plot(A_Feed,'r');
title('小波变换');
subplot(2,1,2);
plot(A_Feed_Rec,'b');
title('小波变换后重构')

%% 归一化处理
% 最大最小值归一化 [Y,PS] = mapminmax(X,YMIN,YMAX);
%归一到0和1之间
simout_Nor = transpose(mapminmax(transpose(simout),0,1));
% Z分数归一化 Z = zscore(X) 如果X是一个矩阵，那么Z是一个与X大小相同的矩阵，Z的每一列都有平均值0和标准偏差1
%设置均值为0，方差为1
%均不改变数据时序特征
simout_Z = zscore(simout);

figure
subplot(3,1,1);
plot(simout(1:500,1));
title('原始数据')
subplot(3,1,2);
plot(simout_Nor(1:500,1))
title('最大最小值归一化')
subplot(3,1,3);
plot(simout_Z(1:500,1));
title('Z分数归一化');

%% 任务二：
%% 主成分分析降维，PCA降维
%直接采用matlab的pca函数
% [coeff,score,latent,tsquared,explained,mu] = pca(___)
%explained(即每个主成分解释的总方差的百分比），mu（即X中每个变量的估计均值）
simout_P = zscore(simout);
% R = corrcoef(simout_P);
% [coeff,latent,explained] = pcacov(R);
% %构造与vecl同维数的元素为±1的矩阵
% f = repmat(sign(sum(coeff)),size(coeff,1),1);
% coeff2 = coeff.*f;
% num = find(latent>2,1,'last');
% df = simout_P * coeff2(:,1:num);
% %计算综合得分
% tf = df * explained(1:num)/100;
% [stf,ind]=sort(tf,'descend');
% stf = stf';
% ind = ind';

[~,~,~,tsquared,explained,mu] = pca(simout_P);
num = find(explained>0,1,'last');
explained_pc = explained(1:num,1);

contribution1 = explained(1:num,1);
contribution2 = sum(contribution1);

for i=1:num
    fprintf('第%d个主成分的贡献度为%f%%\n',i,explained_pc(i,1));
end

figure();
ps.ymin=0;
ps.ymax=1;
[in3,ps]=mapminmax(simout',ps);

[coeff, score, latent] = pca(in3);
% 根据贡献度排序
[~, idx] = sort(latent, 'descend');
sortedCoeff = coeff(:, idx);
sortedLatent = latent(idx);
% 计算贡献度的百分比
contributionPercent = sortedLatent / sum(sortedLatent) * 100;
% 绘制贡献度百分比柱状图
bar(contributionPercent);
title('主成分分析');
xlabel('主成分');
ylabel('贡献度 (%)');

%% 关联分析
R = corrcoef(simout_Nor);%皮尔逊相关系数
etea = 0.8;%阈值,两个变量的相关系数要在阈值以上才会选取
R = abs(R);
R_1 = R.*tril(ones(41,41),-1);%下三角
[row, col] = find(R_1>etea);%找相关度高于阈值的变量组
Num = size(row);

for i=1:Num
    A(i,:) = [row(i), col(i), R_1(row(i), col(i))];
    fprintf('强线性相关的两个维度是：第%d个维度和第%d个维度，两者的相关系数为：%f\n',row(i), col(i), R_1(row(i), col(i)));
end
%得到结果：第7个、第13个和第16个的皮尔逊相关系数大于0.8，可从figure1图上看出

X_time = zeros(size(simout_Nor,1),1);
for i = 1:1:size(simout_Nor)
    X_time(i,1) = 1;
end

figure
h = heatmap(R, 'FontSize',10,'FontName','Times New Roman');

%三个变量的时序图
%变化趋势相关
figure
subplot(3,1,1);
plot(1:500,simout_Nor(1:500,7));
title('第7个变量');
subplot(3,1,2);
plot(1:500,simout_Nor(1:500,13));
title('第13个变量');
subplot(3,1,3);
plot(1:500,simout_Nor(1:500,16));
title('第16个变量');

%% 回归分析
%使用最小二乘，设计第20个和第22个的变量的预测
%使用预测模型，可以由已知的一个变量获得另一个变量的取值
figure
x = simout_Nor(:,20);
y = simout_Nor(:,22);
scatter(x,y,'.') %原数据点，散点图
hold on

%[p,s] = polyfit(x,y,n); 多项式曲线拟合
[p,s] = polyfit(x,y,1);  

%[y,delta] = polyval(p,x,s); 多项式计算
[y1,delta] = polyval(p,x,s);
plot(x,y1,'r','LineWidth',3);
legend('data points','fitting line')
title('第二十个和二十二个变量线性回归')
fprintf('线性回归方程为：y = %fx + %e\n 回归曲线误差为：%f\n',p(1),p(2),rms(delta));

%% 多元线性回归
%多元线性回归分析，并绘制回归预测结果的三维图像
simout_wde = wdenoise(simout); %数据去噪
simout_mm = (mapminmax(simout_wde',0,1))'; %数据归一化
x1 = simout_mm(1:7201,11); %过程变量1,强关联性7
x2 = simout_mm(1:7201,18); %过程变量2，强关联性13
x = [x1,x2];
y = simout_mm(1:7201,22); %成分变量，强关联性16
x_o = ones(size(x,1),1);
x_o = [x_o,x];
para = inv(x_o'*x_o)*x_o'*y
y_n1 = para(1)+x_o(:,2:end)*para(2:end);
%计算回归模型误差: 均方误差MSE，误差均方根RMSE
error = y_n1-y;
MAE1 = sum(abs(error))/size(x1,1);
MSE1 = error'*error/size(x1,1);
RMSE1 = MSE1^(1/2);
figure
x0 = linspace(-0.2,1.2);
y0 = linspace(-0.2,1.2);
[X,Y] = meshgrid(x0,y0);
Z = para(1)+para(2)*X+para(3)*Y;
mesh(X,Y,Z);
xlabel('过程变量1');ylabel('过程变量2');zlabel('成分变量')
hold on;
scatter3(x1,x2,y,'+');
title('成分变量回归预测');

% x3 = simout_Nor(:,11); %过程变量1,强关联性7
% x4 = simout_Nor(:,18); %过程变量2，强关联性13
% x22 = [x3,x4];
% y2 = simout_Nor(:,22); %成分变量，强关联性16

% 使用fitlm拟合线性回归模型，并显示模型公式、估计系数和汇总统计量
mdl = fitlm(x,y)

% 输出残差
cancha = mdl.Residuals;   

%% 多元岭回归分析
% 三维岭回归分析，使用岭回归分析，设计两个过程变量和一个成分变量的岭回归分析，并绘制回归预测结果的三维图像
X1 = simout_mm(1:7201,11); %过程变量1
X2 = simout_mm(1:7201,18); %过程变量2
Y = simout_mm(1:7201,22); %成分变量

% 标准化处理
simout_error = [X1, X2, Y];
simout_error1 = zscore(simout_error);

% 设置正则化参数
lambda = 1:0.1:10;

X = simout_error1(:, 1:2);
Y = simout_error1(:, 3);

% 使用 ridge 函数进行岭回归拟合
[B] = ridge(Y, X, lambda, 0);

% 计算预测值
y_pred = [ones(size(X, 1), 1), X] * B;

% 计算拟合误差
error = Y - y_pred(:, end);
MAE2 = sum(abs(error)) / size(X1, 1);
MSE2 = error' * error / size(X1, 1);
RMSE2 = MSE2^(1/2);

% 绘制三维岭回归图像
figure;
x0 = linspace(0, 1, 50);
y0 = linspace(0, 1, 50);
[X, Y] = meshgrid(x0, y0);
Z = B(1) + B(2) * X + B(3) * Y;
mesh(X, Y, Z);
xlabel('过程变量1');
ylabel('过程变量2');
zlabel('成分变量');
hold on;
scatter3(x1,x2,y,'+');
title('三维岭回归预测');  

%% 任务三：
%% 故障诊断，设置标签
simout_lab1=[simout_err1   1*ones(7201,1)];
simout_lab2=[simout_err2   2*ones(7201,1)];
simout_lab3=[simout_err3   3*ones(7201,1)];
simout_lab4=[simout_err4   4*ones(7201,1)];
simout_lab5=[simout_err5   5*ones(7201,1)];
simout=[simout   6*ones(7201,1)];

%% 第一步 读取数据
%交错
% input=[];
% output=[];
% for i=1:7201
% input=[input;simout_lab2(i,1:41); simout_lab7(i,1:41)];    
% output=[output;simout_lab2(i,42); simout_lab7(i,42)];
% end 
% input;
% output;
%四段
% input=[simout_lab2(1:3000,1:41); simout_lab7(1:3000,1:41);simout_lab2(3001:6001,1:41); simout_lab7(3001:6000,1:41);simout_lab2(6001:7201,1:41); simout_lab7(6001:7201,1:41);];    
% output=[simout_lab2(1:3000,42); simout_lab7(1:3000,42);simout_lab2(3001:6001,42); simout_lab7(3001:6000,42);simout_lab2(6001:7201,42); simout_lab7(6001:7201,42);];
%2段

[Train1,Test1] = crossvalind('HoldOut',length(simout_lab1), 0.3);%三分测试集
[Train2,Test2] = crossvalind('HoldOut',length(simout_lab2), 0.3);
[Train3,Test3] = crossvalind('HoldOut',length(simout_lab3), 0.3);
[Train4,Test4] = crossvalind('HoldOut',length(simout_lab4), 0.3);
[Train5,Test5] = crossvalind('HoldOut',length(simout_lab5), 0.3);
[Train6,Test6] = crossvalind('HoldOut',length(simout), 0.3);


simout_train=[simout_lab1(Train1,:);simout_lab2(Train2,:);simout_lab3(Train3,:);simout_lab4(Train4,:);simout_lab5(Train5,:);simout(Train6,:)];%训练集
simout_test=[simout_lab1(Test1,:);simout_lab2(Test2,:);simout_lab3(Test3,:);simout_lab4(Test4,:);simout_lab5(Test5,:);simout(Test6,:)];%测试集
% simout_train=[simout_lab1(Train1,:);simout_lab2(Train2,:);simout_lab3(Train3,:)];%训练集
% simout_test=[simout_lab1(Test1,:);simout_lab2(Test2,:);simout_lab3(Test3,:)];%测试集

z1 = zeros(5041,1);
z2 = ones(5041,1);
z3 = ones(5041,1)*2;
z4 = ones(5041,1)*3;
z5 = ones(5041,1)*4;
z6 = ones(5041,1)*5;
Z = [z1;z2;z3;z4;z5;z6];
Z = categorical(Z);

c1 = zeros(2160,1);
c2 = ones(2160,1);
c3 = ones(2160,1)*2;
c4 = ones(2160,1)*3;
c5 = ones(2160,1)*4;
c6 = ones(2160,1)*5;
C = [c1;c2;c3;c4;c5;c6];
C = categorical(C);

%% 第二步 设置训练数据和预测数据
input_train = simout_train(:,1:41)';
output_train= simout_train(:,42)';
input_test = simout_test(:,1:41)';
output_test= simout_test(:,42)';
%节点个数
inputnum=41; % 输入层节点数量
hiddennum=30;% 隐含层节点数量
outputnum=1; % 输出层节点数量
%% 第三步 训练样本数据归一化
[inputn,inputps]=mapminmax(input_train);%归一化到[-1,1]之间，inputps用来作下一次同样的归一化
[outputn,outputps]=mapminmax(output_train);
%% 第四步 构建BP神经网络
net=newff(inputn,outputn,hiddennum,{'tansig','purelin'},'trainlm');% 建立模型，传递函数使用purelin，采用梯度下降法训练

W1 = net. iw{1, 1};%输入层到中间层的权值
B1 = net.b{1};%中间各层神经元阈值

W2 = net.lw{2,1};%中间层到输出层的权值
B2 = net. b{2};%输出层各神经元阈值

%% 第五步 网络参数配置（ 训练次数，学习速率，训练目标最小误差等）
net.trainParam.epochs=1000;         % 训练次数，这里设置为1000次
net.trainParam.lr=0.01;             % 学习速率，这里设置为0.01
net.trainParam.goal=1e-9;           % 训练目标最小误差，这里设置为0.00001

%% 第六步 BP神经网络训练
net=train(net,inputn,outputn);%开始训练，其中inputn,outputn分别为输入输出样本

%% 第七步 测试样本归一化
inputn_test=mapminmax('apply',input_test,inputps);% 对样本数据进行归一化

%% 第八步 BP神经网络预测
an=sim(net,inputn_test); %用训练好的模型进行仿真

%% 第九步 预测结果反归一化与误差计算     
test_simu=mapminmax('reverse',an,outputps); %把仿真得到的数据还原为原始的数量级

for i=1:length(test_simu)
    if (test_simu(i)<=1.5)
        test_simu(i)=1;
    end
    if (test_simu(i)>1.5&&test_simu(i)<2.5)
        test_simu(i)=2;
    end
    if (test_simu(i)>=2.5&&test_simu(i)<3.5)
        test_simu(i)=3;
    end
    if (test_simu(i)>=3.5&&test_simu(i)<4.5)
        test_simu(i)=4;
    end
    if (test_simu(i)>=4.5&&test_simu(i)<5.5)
        test_simu(i)=5;
    end
    if (test_simu(i)>=5.5)
        test_simu(i)=6;
    end
end

error=test_simu-output_test;      %预测值和真实值的误差

%% 绘制混淆矩阵
% 混淆矩阵
confusion_matrix = confusionmat(output_test,test_simu);
mat = confusion_matrix ;
% 标签
label = {'标签1','标签2','标签3','标签4','标签5','标签6'};

% 混淆矩阵主题颜色
% 可通过各种拾色器获得rgb色值
maxcolor = [191,54,12]; % 最大值颜色
mincolor = [255,255,255]; % 最小值颜色
% 绘制坐标轴
m = length(mat);
imagesc(1:m,1:m,mat)
xticks(1:m)
xlabel('预测类','fontsize',10.5)
xticklabels(label)
yticks(1:m)
ylabel('真实类','fontsize',10.5)
yticklabels(label)
title('BP神经网络分类')

% 构造渐变色
mymap = [linspace(mincolor(1)/255,maxcolor(1)/255,64)',...
         linspace(mincolor(2)/255,maxcolor(2)/255,64)',...
         linspace(mincolor(3)/255,maxcolor(3)/255,64)'];

colormap(mymap)
colorbar()

%色块填充数字
for i = 1:m
    for j = 1:m
        text(i,j,num2str(mat(j,i)),...
            'horizontalAlignment','center',...
            'verticalAlignment','middle',...
            'fontname','Times New Roman',...
            'fontsize',10);
    end
end

% 绘制散点图
figure('units','normalized','position',[0.119 0.2 0.38 0.5])
a=size(error,2);
x=linspace(1,a,a);
subplot(3,1,1)
scatter(x,output_test,'b')
legend('期望值')
title('故障标签')
subplot(3,1,2)
scatter(x,test_simu)
legend('预测值')
title('预测标签')
subplot(3,1,3)
 plot(error,'-*r');
 title('误差')

 
%绘制连续值
figure(1)
plot(test_simu,':og')
hold on
plot(test_simu,'-*');
legend('预测输出','期望输出')
title('BP网络预测输出','fontsize',12)
ylabel('函数输出','fontsize',12)
xlabel('样本','fontsize',12)


% 预测误差
%plot(error,'square','MarkerFaceColor','b')

[c,l]=size(output_test);
MAE1=sum(abs(error))/l;
MSE1=error*error'/l;
RMSE1=MSE1^(1/2);
disp(['-----------------------误差计算--------------------------'])
disp(['隐含层节点数为',num2str(hiddennum),'时的误差结果如下：'])
disp(['平均绝对误差MAE为： ',num2str(MAE1)])
disp(['均方误差MSE为： ',num2str(MSE1)])
disp(['均方根误差RMSE为： ',num2str(RMSE1)])


%% roc

labels = unique(output_test);
num_labels = length(labels);

% temp1=output_test'
% temp2=test_simu'
for i = 1:num_labels
   temp1 = double(output_test == i);
   temp2 = double(test_simu == i);  
    [TPR, FPR, c, AUC] = perfcurve(temp1, temp2, 1);
    disp(['Label ', num2str(i), ' AUC: ', num2str(AUC)]);
    figure
    plot(TPR, FPR,'r-','linewidth',1.5);
    title(['BP神经网络ROC曲线', num2str(i)]);
    xlabel('假正例率');
    ylabel('真正例率');
    
text1=strcat(' AUC=',num2str(AUC));
legend(text1);
end

