%% 风电数据实验-代码实例
clc;
clear all;
close all;
warning('off', 'all');

%% 1 - 读取数据任务2-风电数据仿真实验数据
% 读取 Excel 文件，第一行作为列名
data_ori = readtable('任务2-风电数据仿真实验数据.xlsx', 'PreserveVariableNames', true);
data_ori = data_ori(:, 8:end); % 选择第8列及以后的数据
data_all = data_ori;

%% 2 - 缺失值与异常值处理

% 1. 检查 data_ori 数据框是否有缺失值，如果有缺失值使用向前填充（forward fill）的方式填补缺失值
data_firpre = fillmissing(data_ori, 'previous');

% 2. 检查功率列是否有异常值，出现的话用前后均值替换

% 获取功率列
power_column = data_firpre{:,6};

% 遍历功率列，检查负值
for i = 1:length(power_column) 
    if power_column(i) < 0 % 如果是负值
        % 计算前后均值
        valid_values = [];
        
        % 检查前一个值
        if i > 1 && power_column(i - 1) >= 0
            valid_values = [valid_values; power_column(i - 1)];
        end
        
        % 检查后一个值
        if i < length(power_column) && power_column(i + 1) >= 0
            valid_values = [valid_values; power_column(i + 1)];
        end
        
        % 用前后均值替换负值
        if ~isempty(valid_values) % 如果有有效值
            power_column(i) = mean(valid_values);
        end
    end
end

% 更新 data_firpre 中的功率列
data_firpre{:, 6} = power_column;

% 将更新后的数据框赋值给 data
data = data_firpre;
%% 3 - 划分数据集，每96个点代表一天的数据，按天数的8:2划分
points_per_day = 96;

% 计算总天数
total_days = floor(height(data) / points_per_day);

% 按8:2的比例划分天数
train_days = floor(total_days * 0.8);
test_days = total_days - train_days;

% 确保划分点是96的倍数
splitPoint = train_days * points_per_day;

% 划分数据集
train_data = data(1:splitPoint, :);
test_data = data(splitPoint + 1:end, :);

disp(['训练集大小: ', num2str(size(train_data, 1)), ' x ', num2str(size(train_data, 2))]);
disp(['测试集大小: ', num2str(size(test_data, 1)), ' x ', num2str(size(test_data, 2))]);

disp(['训练集天数: ', num2str(train_days)]);
disp(['测试集天数: ', num2str(test_days)]);

%% 4 - 风电场数据特征分析
% 提取相关列（针对训练集）
wind_speed = train_data{:, 1};  % 风速
wind_direction = train_data{:, 2};  % 风向
wind_power = train_data{:, end};  % 风电功率

% 1. 风速功率散点图
figure;
scatter(wind_speed, wind_power);
xlabel('风速 (m/s)');
ylabel('风电功率 (mW)');
title('风速与风电功率散点图');

% 2. 风速频率直方图--自己写


% 3. 风向功率散点图--自己写


% 4. 风向玫瑰图
figure;
% 将风向数据分成36个等间隔的方向区段
numDirections = 36;
windDirectionBins = linspace(0, 360, numDirections + 1);
windDirectionCounts = histcounts(wind_direction, windDirectionBins);
windDirectionAngles = windDirectionBins(1:end-1) + diff(windDirectionBins)/2;
polarplot(deg2rad([windDirectionAngles windDirectionAngles(1)]), ...
          [windDirectionCounts windDirectionCounts(1)], ...
          '-o');
title('风向玫瑰图');

% 5. 风向频率直方图--自己写


% 6. 统计特征

% 初始化存储统计特征的表格
statsTable = array2table(zeros(6, 3), 'VariableNames', {'均值', '标准差' '极差'}, 'RowNames', train_data.Properties.VariableNames(1:6));

% 计算统计特征
for col = 1:6
    data_fea = train_data{:, col};
    
    meanValue = mean(data_fea );
    stdDevValue = std(data_fea);
     rangeValue = range(data_fea);
    
    statsTable{col, '均值'} = meanValue;
    statsTable{col, '标准差'} = stdDevValue;
    statsTable{col, '极差'} = rangeValue;
end

% 显示统计特征表格
disp('统计特征:');
disp(statsTable);

%% 5 - 训练集归一化
normalizedtrain_data =train_data;
% 对数值类型的列进行归一化
for col = 1:width(train_data)
    if isnumeric(train_data{:, col}) || islogical(train_data{:, col})
        minValue = min(train_data{:, col});
        maxValue = max(train_data{:, col});
        normalizedtrain_data{:, col} = (train_data{:, col} - minValue) / (maxValue - minValue);
    end
end

%% 6 - DBSCAN聚类去异常值（使用风速和功率）
% 准备DBSCAN输入数据
dbscan_data = [normalizedtrain_data{:, 1}, normalizedtrain_data{:, end}]; % 风速和功率

% 设置DBSCAN参数
epsilon = 0.1; % 邻域半径
minPts = 200; % 最小点数

% 进行DBSCAN聚类
clusterIndices = dbscan(dbscan_data, epsilon, minPts);

% 可视化DBSCAN聚类结果
figure;
gscatter(dbscan_data(:,1), dbscan_data(:,2), clusterIndices);
xlabel('归一化风速');
ylabel('归一化功率');
title('DBSCAN聚类结果');
grid on;

% 去除噪声点（标签为-1的点）
validPoints = clusterIndices ~= -1;
cleaned_data = normalizedtrain_data(validPoints, :);

% 可视化清洗后的数据
figure;
scatter(cleaned_data{:, 1}, cleaned_data{:, end});
xlabel('归一化风速');
ylabel('归一化功率');
title('清洗后的风速-功率散点图');
grid on;
%% 7 - 相关性分析
% 计算Pearson相关系数矩阵
corrMatrix = corr(cleaned_data{:, 1:end});

% 可视化相关性热力图
figure;
heatmap(cleaned_data.Properties.VariableNames(1:end), ...
        cleaned_data.Properties.VariableNames(1:end), ...
        corrMatrix);
title('特征相关性热力图');

% 筛选与功率相关性绝对值大于0.2的特征
power_corr = abs(corrMatrix(:, end)); % 最后一列是功率
selected_features = power_corr > 0.2;
selected_features(end) = false; % 排除功率自身

disp('筛选后的特征:');
disp(cleaned_data.Properties.VariableNames(selected_features));
%% 8-K-means聚类
%% 9-建模
%% 10-测试数据归一化与类别判断
%% 11-预测和评估
