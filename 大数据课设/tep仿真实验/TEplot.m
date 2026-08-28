% 这段代码用于绘制TE(Tennessee Eastman)问题模拟的数据
% 假设模拟时间在向量"tout"中，工厂输出在矩阵"simout"中，
% 工厂操纵变量在矩阵"xmv"中

% 第一部分：设置数据结构和变量
% 创建TEdata结构体，用于存储输出数据
TEdata.xy = [tout(:) simout(:,1:41)];  % 将时间和前41列输出数据合并
TEdata.iy = cell(1,41);  % 初始化索引单元数组
for i=1:41; TEdata.iy{i}=i; end  % 填充索引值1到41

% 初始化标题、y轴标签和x轴标签的单元数组
TEdata.title = cell(1,41); 
TEdata.ylabel = cell(1,41);
TEdata.xlabel = cell(1,41); 
for i=1:41; TEdata.xlabel{i}='小时'; end  % 所有x轴标签设为'小时'

TEdata.layout = '2x2';  % 设置默认布局为2x2网格

% 为前22个变量设置标题和y轴标签（中文版）
TEdata.title{1} = 'A进料'; TEdata.ylabel{1} = '千标准立方米/小时';
TEdata.title{2} = 'D进料'; TEdata.ylabel{2} = '千克/小时';
TEdata.title{3} = 'E进料'; TEdata.ylabel{3} = '千克/小时';
TEdata.title{4} = 'A和C进料'; TEdata.ylabel{4} = '千标准立方米/小时';
TEdata.title{5} = '循环流量'; TEdata.ylabel{5} = '千标准立方米/小时';
TEdata.title{6} = '反应器进料速率'; TEdata.ylabel{6} = '千标准立方米/小时';
TEdata.title{7} = '反应器压力'; TEdata.ylabel{7} = '千帕表压';
TEdata.title{8} = '反应器液位'; TEdata.ylabel{8} = '%';
TEdata.title{9} = '反应器温度'; TEdata.ylabel{9} = '摄氏度';
TEdata.title{10} = '吹扫速率'; TEdata.ylabel{10} = '千标准立方米/小时';
TEdata.title{11} = '产品分离器温度'; TEdata.ylabel{11} = '摄氏度';
TEdata.title{12} = '产品分离器液位'; TEdata.ylabel{12} = '%';
TEdata.title{13} = '产品分离器压力'; TEdata.ylabel{13} = '千帕表压';
TEdata.title{14} = '产品分离器底流'; TEdata.ylabel{14} = '立方米/小时';
TEdata.title{15} = '汽提塔液位'; TEdata.ylabel{15} = '%';
TEdata.title{16} = '汽提塔压力'; TEdata.ylabel{16} = '千帕表压';
TEdata.title{17} = '汽提塔底流'; TEdata.ylabel{17} = '立方米/小时';
TEdata.title{18} = '汽提塔温度'; TEdata.ylabel{18} = '摄氏度';
TEdata.title{19} = '汽提塔蒸汽流量'; TEdata.ylabel{19} = '千克/小时';
TEdata.title{20} = '压缩机功率'; TEdata.ylabel{20} = '千瓦';
TEdata.title{21} = '反应器冷却剂温度'; TEdata.ylabel{21} = '摄氏度';
TEdata.title{22} = '分离器冷却剂温度'; TEdata.ylabel{22} = '摄氏度';

% 为23-41号变量设置y轴标签为'摩尔百分比'
for i=23:41, TEdata.ylabel{i} = '摩尔百分比'; end

% 定义组分名称
comps = ['A','B','C','D','E','F','G','H'];

% 为23-28号变量设置标题（反应器组分）
for i=23:28, TEdata.title{i} = ['组分 ',comps(i-22),' 到反应器']; end

% 为29-36号变量设置标题（吹扫组分）
for i=29:36, TEdata.title{i} = ['组分 ',comps(i-28),' 在吹扫中']; end

% 为37-41号变量设置标题（产品组分）
for i=37:41, TEdata.title{i} = ['组分 ',comps(i-33),' 在产品中']; end

% 第二部分：设置操纵变量(MV)数据结构
% 创建TEmvs结构体，用于存储操纵变量数据
TEmvs.xy = [tout(:) xmv(:,1:12)];  % 将时间和前12列操纵变量数据合并
TEmvs.iy = cell(1,12);  % 初始化索引单元数组
for i=1:12; TEmvs.iy{i} = i; end  % 填充索引值1到12

% 初始化标题、y轴标签和x轴标签的单元数组
TEmvs.title = cell(1,12); 
TEmvs.ylabel = cell(1,12);
TEmvs.xlabel = cell(1,12); 
for i=1:41; TEmvs.xlabel{i} = '小时'; end  % 所有x轴标签设为'小时'

TEmvs.layout = '2x2';  % 设置默认布局为2x2网格

% 为操纵变量设置标题和y轴标签（中文版）
TEmvs.title{1} = 'D进料'; TEmvs.ylabel{1} = '%';
TEmvs.title{2} = 'E进料'; TEmvs.ylabel{2} = '%';
TEmvs.title{3} = 'A进料'; TEmvs.ylabel{3} = '%';
TEmvs.title{4} = 'A和C进料'; TEmvs.ylabel{4} = '%';
TEmvs.title{5} = '循环'; TEmvs.ylabel{5} = '%';
TEmvs.title{6} = '吹扫'; TEmvs.ylabel{6} = '%';
TEmvs.title{7} = '分离器'; TEmvs.ylabel{7} = '%';
TEmvs.title{8} = '汽提塔'; TEmvs.ylabel{8} = '%';
TEmvs.title{9} = '蒸汽'; TEmvs.ylabel{9} = '%';
TEmvs.title{10} = '反应器冷却剂'; TEmvs.ylabel{10} = '%';
TEmvs.title{11} = '冷凝器冷却剂'; TEmvs.ylabel{11} = '%';
TEmvs.title{12} = '搅拌器'; TEmvs.ylabel{12} = '%';

%% 第三部分：创建图形界面
% 关闭已存在的图形窗口
if exist('FIg1')
    close(FIg1);
end
if exist('FIg2')
    close(FIg2)
end

% 创建第一个图形窗口(FIg1)用于显示输出变量
if ~exist('FIg1')
   FIg1 = figure;  % 创建新图形窗口
   % 设置图形窗口属性
   set(FIg1,'Units','points',...
      'CloseRequestFcn','delete([FIg, FIg1]); clear FIg FIg1');  % 关闭时清除相关变量
   Pos = get(gcf,'Position');  % 获取当前图形位置
end

% 对第7个输出变量（反应器压力）进行小波去噪
denoised_signal = wdenoise(simout(:,7), 'DenoisingMethod', 'Bayes', 'Wavelet', 'sym4');

% 在FIg1中绘制原始信号和去噪后的信号
figure(FIg1);
plot(tout, simout(:,7), 'b');  % 绘制原始信号（蓝色）
hold on;
plot(tout, denoised_signal, 'r', 'LineWidth', 1.5);  % 绘制去噪信号（红色）
hold off;
xlabel('小时');  % 设置x轴标签
ylabel(TEdata.ylabel(7));  % 设置y轴标签
title([TEdata.title(7) ' (蓝色:原始, 红色:去噪)']);  % 设置图形标题
legend('原始信号', '小波去噪');

% 第四部分：设置信号选择GUI
if ~exist('FIg')
   % 创建信号选择图形界面
   FIg = figure('Units','points',...
   'CloseRequestFcn','delete([FIg, FIg1]); clear FIg FIg1',...  % 关闭时清除相关变量
	'MenuBar','none',...  % 不显示菜单栏
	'Position',[Pos(1:2)+[20 -60] 180 40],...  % 设置位置
	'Name','信号选择',...  % 窗口名称
   'NumberTitle','off');  % 不显示数字标题
   
   % 定义回调函数：当选择不同信号时更新主图形
   CALLback = ['Sig=get(gcbo,''Value''); figure(FIg1);'...
         'denoised_signal = wdenoise(simout(:,Sig), ''DenoisingMethod'', ''Bayes'', ''Wavelet'', ''sym4'');'...
         'plot(tout, simout(:,Sig), ''b''); hold on;'...
         'plot(tout, denoised_signal, ''r'', ''LineWidth'', 1.5); hold off;'...
         'title([TEdata.title(Sig) '' (蓝色:原始, 红色:去噪)'']);',...
         'xlabel(''小时''); ylabel(TEdata.ylabel(Sig)); legend(''原始信号'', ''小波去噪'');',...
         'figure(FIg)'];
         
	% 创建弹出菜单控件
	uicontrol('Parent',FIg,'Units','points', ...
	'callback',CALLback,...  % 设置回调函数
	'Position',[20 5 150 20],'String',TEdata.title,...  % 设置位置和选项文本
	'Value',7,'Style','popup');  % 默认选择第7个信号
else
    figure(FIg)  % 如果窗口已存在，则将其置前
end

% 第五部分：创建操纵变量图形窗口
if ~exist('FIg2')
   FIg2 = figure;  % 创建新图形窗口
   % 设置图形窗口属性
   set(FIg2,'Units','points',...
      'CloseRequestFcn','delete([FIgM, FIg2]); clear FIgM FIg2');  % 关闭时清除相关变量
   Pos = get(gcf,'Position');  % 获取当前图形位置
end

% 对第10个操纵变量（反应器冷却剂）进行小波去噪
denoised_mv = wdenoise(xmv(:,10), 'DenoisingMethod', 'Bayes', 'Wavelet', 'sym4');

% 在FIg2中绘制原始信号和去噪后的信号
figure(FIg2);
plot(tout, xmv(:,10), 'b');  % 绘制原始信号（蓝色）
hold on;
plot(tout, denoised_mv, 'r', 'LineWidth', 1.5);  % 绘制去噪信号（红色）
hold off;
xlabel('小时');  % 设置x轴标签
ylabel(TEmvs.ylabel(10));  % 设置y轴标签
title([TEmvs.title(10) ' (蓝色:原始, 红色:去噪)']);  % 设置图形标题
legend('原始信号', '小波去噪');

% 第六部分：设置操纵变量选择GUI
if ~exist('FIgM')   
   % 创建操纵变量选择图形界面
   FIgM = figure('Units','points',...
   'CloseRequestFcn','delete([FIgM, FIg2]); clear FIgM FIg2',...  % 关闭时清除相关变量
	'MenuBar','none',...  % 不显示菜单栏
	'Position',[Pos(1:2)+[20 -60] 180 40],...  % 设置位置
	'Name','操纵变量选择',...  % 窗口名称
   'NumberTitle','off');  % 不显示数字标题
   
   % 定义回调函数：当选择不同操纵变量时更新主图形
   CALLback = ['Sig=get(gcbo,''Value''); figure(FIg2);'...
         'denoised_mv = wdenoise(xmv(:,Sig), ''DenoisingMethod'', ''Bayes'', ''Wavelet'', ''sym4'');'...
         'plot(tout, xmv(:,Sig), ''b''); hold on;'...
         'plot(tout, denoised_mv, ''r'', ''LineWidth'', 1.5); hold off;'...
         'title([TEmvs.title(Sig) '' (蓝色:原始, 红色:去噪)'']);',...
         'xlabel(''小时''); ylabel(TEmvs.ylabel(Sig)); legend(''原始信号'', ''小波去噪'');',...
         'figure(FIgM)'];
         
	% 创建弹出菜单控件
	uicontrol('Parent',FIgM,'Units','points', ...
	'callback',CALLback,...  % 设置回调函数
	'Position',[20 5 150 20],'String',TEmvs.title,...  % 设置位置和选项文本
	'Value',10,'Style','popup');  % 默认选择第10个操纵变量
end

%% 第七部分：创建箱线图版本（包含去噪前后对比）
% 创建输出变量的箱线图窗口
if ~exist('FIg1_box')
   FIg1_box = figure;  % 创建新图形窗口
   % 设置图形窗口属性
   set(FIg1_box,'Units','points',...
      'CloseRequestFcn','delete([FIg_box, FIg1_box]); clear FIg_box FIg1_box');  % 关闭时清除相关变量
   Pos = get(gcf,'Position');  % 获取当前图形位置
end

% 对第7个输出变量进行小波去噪
denoised_signal = wdenoise(simout(:,7), 'DenoisingMethod', 'Bayes', 'Wavelet', 'sym4');

% 在FIg1_box中绘制原始和去噪后的箱线图
figure(FIg1_box);
subplot(1,2,1);
boxplot(simout(:,7));  % 原始信号箱线图
ylabel(TEdata.ylabel{7});  % 设置y轴标签
title([TEdata.title{7} ' (原始)']);  % 设置图形标题

subplot(1,2,2);
boxplot(denoised_signal);  % 去噪信号箱线图
ylabel(TEdata.ylabel{7});  % 设置y轴标签
title([TEdata.title{7} ' (去噪后)']);  % 设置图形标题

% 设置箱线图信号选择GUI
if ~exist('FIg_box')
   FIg_box = figure('Units','points',...
   'CloseRequestFcn','delete([FIg_box, FIg1_box]); clear FIg_box FIg1_box',...  % 关闭时清除相关变量
    'MenuBar','none',...  % 不显示菜单栏
    'Position',[Pos(1:2)+[20 -60] 180 40],...  % 设置位置
    'Name','信号选择(箱线图)',...  % 窗口名称
    'NumberTitle','off');  % 不显示数字标题
    
   % 定义回调函数：当选择不同信号时更新箱线图
   CALLback_box = ['Sig=get(gcbo,''Value''); figure(FIg1_box);'...
         'denoised_signal = wdenoise(simout(:,Sig), ''DenoisingMethod'', ''Bayes'', ''Wavelet'', ''sym4'');'...
         'subplot(1,2,1); boxplot(simout(:,Sig)); ylabel(TEdata.ylabel{Sig}); title([TEdata.title{Sig} '' (原始)'']);'...
         'subplot(1,2,2); boxplot(denoised_signal); ylabel(TEdata.ylabel{Sig}); title([TEdata.title{Sig} '' (去噪后)'']);'...
         'figure(FIg_box)'];
         
    % 创建弹出菜单控件
    uicontrol('Parent',FIg_box,'Units','points', ...
    'callback',CALLback_box,...  % 设置回调函数
    'Position',[20 5 150 20],'String',TEdata.title,...  % 设置位置和选项文本
    'Value',7,'Style','popup');  % 默认选择第7个信号
else
    figure(FIg_box)  % 如果窗口已存在，则将其置前
end

% 第八部分：创建操纵变量箱线图版本（包含去噪前后对比）
% 创建操纵变量的箱线图窗口
if ~exist('FIg2_box')
   FIg2_box = figure;  % 创建新图形窗口
   % 设置图形窗口属性
   set(FIg2_box,'Units','points',...
      'CloseRequestFcn','delete([FIgM_box, FIg2_box]); clear FIgM_box FIg2_box');  % 关闭时清除相关变量
   Pos = get(gcf,'Position');  % 获取当前图形位置
end

% 对第10个操纵变量进行小波去噪
denoised_mv = wdenoise(xmv(:,10), 'DenoisingMethod', 'Bayes', 'Wavelet', 'sym4');

% 在FIg2_box中绘制原始和去噪后的箱线图
figure(FIg2_box);
subplot(1,2,1);
boxplot(xmv(:,10));  % 原始信号箱线图
ylabel(TEmvs.ylabel{10});  % 设置y轴标签
title([TEmvs.title{10} ' (原始)']);  % 设置图形标题

subplot(1,2,2);
boxplot(denoised_mv);  % 去噪信号箱线图
ylabel(TEmvs.ylabel{10});  % 设置y轴标签
title([TEmvs.title{10} ' (去噪后)']);  % 设置图形标题

% 设置操纵变量箱线图选择GUI
if ~exist('FIgM_box')
   FIgM_box = figure('Units','points',...
   'CloseRequestFcn','delete([FIgM_box, FIg2_box]); clear FIgM_box FIg2_box',...  % 关闭时清除相关变量
    'MenuBar','none',...  % 不显示菜单栏
    'Position',[Pos(1:2)+[20 -60] 180 40],...  % 设置位置
    'Name','操纵变量选择(箱线图)',...  % 窗口名称
    'NumberTitle','off');  % 不显示数字标题
    
   % 定义回调函数：当选择不同操纵变量时更新箱线图
   CALLbackM_box = ['Sig=get(gcbo,''Value''); figure(FIg2_box);'...
         'denoised_mv = wdenoise(xmv(:,Sig), ''DenoisingMethod'', ''Bayes'', ''Wavelet'', ''sym4'');'...
         'subplot(1,2,1); boxplot(xmv(:,Sig)); ylabel(TEmvs.ylabel{Sig}); title([TEmvs.title{Sig} '' (原始)'']);'...
         'subplot(1,2,2); boxplot(denoised_mv); ylabel(TEmvs.ylabel{Sig}); title([TEmvs.title{Sig} '' (去噪后)'']);'...
         'figure(FIgM_box)'];
         
    % 创建弹出菜单控件
    uicontrol('Parent',FIgM_box,'Units','points', ...
    'callback',CALLbackM_box,...  % 设置回调函数
    'Position',[20 5 150 20],'String',TEmvs.title,...  % 设置位置和选项文本
    'Value',10,'Style','popup');  % 默认选择第10个操纵变量
else
    figure(FIgM_box)  % 如果窗口已存在，则将其置前
end

%% 第九部分：创建直方图版本（包含去噪前后对比）
% 创建输出变量的直方图窗口
if ~exist('FIg1_hist')
   FIg1_hist = figure;  % 创建新图形窗口
   % 设置图形窗口属性
   set(FIg1_hist,'Units','points',...
      'CloseRequestFcn','delete([FIg_hist, FIg1_hist]); clear FIg_hist FIg1_hist');  % 关闭时清除相关变量
   Pos = get(gcf,'Position');  % 获取当前图形位置
end

% 对第7个输出变量进行小波去噪
denoised_signal = wdenoise(simout(:,7), 'DenoisingMethod', 'Bayes', 'Wavelet', 'sym4');

% 在FIg1_hist中绘制原始和去噪后的直方图
figure(FIg1_hist);
subplot(1,2,1);
histogram(simout(:,7));  % 原始信号直方图
xlabel(TEdata.ylabel{7});  % 设置x轴标签
title([TEdata.title{7} ' (原始)']);  % 设置图形标题

subplot(1,2,2);
histogram(denoised_signal);  % 去噪信号直方图
xlabel(TEdata.ylabel{7});  % 设置x轴标签
title([TEdata.title{7} ' (去噪后)']);  % 设置图形标题

% 设置直方图信号选择GUI
if ~exist('FIg_hist')
   FIg_hist = figure('Units','points',...
   'CloseRequestFcn','delete([FIg_hist, FIg1_hist]); clear FIg_hist FIg1_hist',...  % 关闭时清除相关变量
    'MenuBar','none',...  % 不显示菜单栏
    'Position',[Pos(1:2)+[20 -60] 180 40],...  % 设置位置
    'Name','信号选择(直方图)',...  % 窗口名称
    'NumberTitle','off');  % 不显示数字标题
    
   % 定义回调函数：当选择不同信号时更新直方图
   CALLback_hist = ['Sig=get(gcbo,''Value''); figure(FIg1_hist);'...
         'denoised_signal = wdenoise(simout(:,Sig), ''DenoisingMethod'', ''Bayes'', ''Wavelet'', ''sym4'');'...
         'subplot(1,2,1); histogram(simout(:,Sig)); xlabel(TEdata.ylabel{Sig}); title([TEdata.title{Sig} '' (原始)'']);'...
         'subplot(1,2,2); histogram(denoised_signal); xlabel(TEdata.ylabel{Sig}); title([TEdata.title{Sig} '' (去噪后)'']);'...
         'figure(FIg_hist)'];
         
    % 创建弹出菜单控件
    uicontrol('Parent',FIg_hist,'Units','points', ...
    'callback',CALLback_hist,...  % 设置回调函数
    'Position',[20 5 150 20],'String',TEdata.title,...  % 设置位置和选项文本
    'Value',7,'Style','popup');  % 默认选择第7个信号
else
    figure(FIg_hist)  % 如果窗口已存在，则将其置前
end

% 第十部分：创建操纵变量直方图版本（包含去噪前后对比）
% 创建操纵变量的直方图窗口
if ~exist('FIg2_hist')
   FIg2_hist = figure;  % 创建新图形窗口
   % 设置图形窗口属性
   set(FIg2_hist,'Units','points',...
      'CloseRequestFcn','delete([FIgM_hist, FIg2_hist]); clear FIgM_hist FIg2_hist');  % 关闭时清除相关变量
   Pos = get(gcf,'Position');  % 获取当前图形位置
end

% 对第10个操纵变量进行小波去噪
denoised_mv = wdenoise(xmv(:,10), 'DenoisingMethod', 'Bayes', 'Wavelet', 'sym4');

% 在FIg2_hist中绘制原始和去噪后的直方图
figure(FIg2_hist);
subplot(1,2,1);
histogram(xmv(:,10));  % 原始信号直方图
xlabel(TEmvs.ylabel{10});  % 设置x轴标签
title([TEmvs.title{10} ' (原始)']);  % 设置图形标题

subplot(1,2,2);
histogram(denoised_mv);  % 去噪信号直方图
xlabel(TEmvs.ylabel{10});  % 设置x轴标签
title([TEmvs.title{10} ' (去噪后)']);  % 设置图形标题

% 设置操纵变量直方图选择GUI
if ~exist('FIgM_hist')
   FIgM_hist = figure('Units','points',...
   'CloseRequestFcn','delete([FIgM_hist, FIg2_hist]); clear FIgM_hist FIg2_hist',...  % 关闭时清除相关变量
    'MenuBar','none',...  % 不显示菜单栏
    'Position',[Pos(1:2)+[20 -60] 180 40],...  % 设置位置
    'Name','操纵变量选择(直方图)',...  % 窗口名称
    'NumberTitle','off');  % 不显示数字标题
    
   % 定义回调函数：当选择不同操纵变量时更新直方图
   CALLbackM_hist = ['Sig=get(gcbo,''Value''); figure(FIg2_hist);'...
         'denoised_mv = wdenoise(xmv(:,Sig), ''DenoisingMethod'', ''Bayes'', ''Wavelet'', ''sym4'');'...
         'subplot(1,2,1); histogram(xmv(:,Sig)); xlabel(TEmvs.ylabel{Sig}); title([TEmvs.title{Sig} '' (原始)'']);'...
         'subplot(1,2,2); histogram(denoised_mv); xlabel(TEmvs.ylabel{Sig}); title([TEmvs.title{Sig} '' (去噪后)'']);'...
         'figure(FIgM_hist)'];
         
    % 创建弹出菜单控件
    uicontrol('Parent',FIgM_hist,'Units','points', ...
    'callback',CALLbackM_hist,...  % 设置回调函数
    'Position',[20 5 150 20],'String',TEmvs.title,...  % 设置位置和选项文本
    'Value',10,'Style','popup');  % 默认选择第10个操纵变量
else
    figure(FIgM_hist)  % 如果窗口已存在，则将其置前
end