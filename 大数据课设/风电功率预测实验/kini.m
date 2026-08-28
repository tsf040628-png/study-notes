%% 风电数据实验-代码实例
clc;
clear all;
close all;
warning('off', 'all');

%% 1 - 读取数据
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
subplot(3, 2, 1);
scatter(wind_speed, wind_power);
xlabel('风速 (m/s)');
ylabel('风电功率 (mW)');
title('风速与风电功率散点图');
grid on;

% 2. 风速频率直方图
subplot(3, 2, 2);
histogram(wind_speed, 20); % 使用20个bin
xlabel('风速 (m/s)');
ylabel('频率');
title('风速频率直方图');
grid on;

% 3. 风向功率散点图
subplot(3, 2, 3);
scatter(wind_direction, wind_power);
xlabel('风向 (度)');
ylabel('风电功率 (mW)');
title('风向与风电功率散点图');
grid on;

% 4. 风向玫瑰图
subplot(3, 2, 4);
% 将风向数据分成36个等间隔的方向区段
numDirections = 36;
windDirectionBins = linspace(0, 360, numDirections + 1);
windDirectionCounts = histcounts(wind_direction, windDirectionBins);
windDirectionAngles = windDirectionBins(1:end-1) + diff(windDirectionBins)/2;
polarplot(deg2rad([windDirectionAngles windDirectionAngles(1)]), ...
          [windDirectionCounts windDirectionCounts(1)], ...
          '-o');
title('风向玫瑰图');

% 5. 风向频率直方图
subplot(3, 2, 5);
histogram(wind_direction, 36); % 使用36个bin对应360度
xlabel('风向 (度)');
ylabel('频率');
title('风向频率直方图');
grid on;

% 6. 统计特征

% 初始化存储统计特征的表格
statsTable = array2table(zeros(6, 3), 'VariableNames', {'均值', '标准差', '极差'}, 'RowNames', train_data.Properties.VariableNames(1:6));

% 计算统计特征
for col = 1:6
    data_fea = train_data{:, col};
    
    meanValue = mean(data_fea);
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
normalizedtrain_data = train_data;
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
subplot(1, 2, 1);
gscatter(dbscan_data(:,1), dbscan_data(:,2), clusterIndices);
xlabel('归一化风速');
ylabel('归一化功率');
title('DBSCAN聚类结果');
grid on;

% 去除噪声点（标签为-1的点）
validPoints = clusterIndices ~= -1;
cleaned_data = normalizedtrain_data(validPoints, :);

% 可视化清洗后的数据
subplot(1, 2, 2);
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

%% 8 - K-means聚类
% 使用筛选后的特征
features_for_clustering = cleaned_data{:, selected_features};

% 使用肘部法确定最佳聚类数
max_clusters = 10;
sum_of_squared_distances = zeros(max_clusters, 1);

for k = 1:max_clusters
    [~, ~, sumd] = kmeans(features_for_clustering, k, 'Replicates', 10);
    sum_of_squared_distances(k) = sum(sumd);
end

% 可视化肘部法结果
figure;
plot(1:max_clusters, sum_of_squared_distances, '-o');
xlabel('聚类数 k');
ylabel('误差平方和 (SSE)');
title('肘部法确定最佳聚类数');
grid on;

% 选择最佳聚类数（这里假设为4，根据肘部法结果调整）
optimal_k = 4;
[idx, centroids] = kmeans(features_for_clustering, optimal_k);

% 可视化聚类结果（使用风速和功率）
figure;
subplot(2, 3, 1); % 使用2x3网格布局
gscatter(cleaned_data{:, 1}, cleaned_data{:, end}, idx);
xlabel('归一化风速');
ylabel('归一化功率');
title('K-means聚类结果 (k=4)');
grid on;

% 可视化每个聚类的风速功率散点图
for i = 1:optimal_k
    subplot(2, 3, i+1); % 使用2x3网格布局
    cluster_data = cleaned_data(idx == i, :);
    scatter(cluster_data{:, 1}, cluster_data{:, end});
    xlabel('归一化风速');
    ylabel('归一化功率');
    title(['类别 ', num2str(i)]);
    grid on;
end

%% 9 - 建模
% 准备训练数据
X = features_for_clustering;
y = cleaned_data{:, end};

% 划分训练集和验证集（80%训练，20%验证）
cv = cvpartition(size(X,1), 'HoldOut', 0.2);
X_train = X(cv.training,:);
y_train = y(cv.training,:);
X_val = X(cv.test,:);
y_val = y(cv.test,:);

% 方法1: 支持向量机回归 (SVR)
svr_model = fitrsvm(X_train, y_train, 'KernelFunction', 'rbf', 'Standardize', true);

% 方法2: BP神经网络
net = feedforwardnet(10); % 一个隐藏层，10个神经元
net.trainParam.showWindow = 1; % 关闭训练窗口
net = train(net, X_train', y_train'); % 注意转置

% 预测并评估
% SVR预测
y_pred_svr = predict(svr_model, X_val);

% BP神经网络预测
y_pred_bp = net(X_val')';

% 计算评估指标
mae_svr = mean(abs(y_pred_svr - y_val));
rmse_svr = sqrt(mean((y_pred_svr - y_val).^2));

mae_bp = mean(abs(y_pred_bp - y_val));
rmse_bp = sqrt(mean((y_pred_bp - y_val).^2));

% 显示结果
disp('模型评估结果:');
disp(table(mae_svr, rmse_svr, mae_bp, rmse_bp, ...
           'VariableNames', {'SVR_MAE', 'SVR_RMSE', 'BP_MAE', 'BP_RMSE'}));

% 可视化预测结果
figure;
plot(y_val, 'b', 'DisplayName', '实际值');
hold on;
plot(y_pred_svr, 'r', 'DisplayName', 'SVR预测');
plot(y_pred_bp, 'g', 'DisplayName', 'BP神经网络预测');
xlabel('样本');
ylabel('归一化功率');
title('模型预测结果比较');
legend;
grid on;
hold off;

%% 10 - 测试数据归一化与类别判断
% 测试数据归一化
normalized_test_data = test_data;
for col = 1:width(test_data)
    if isnumeric(test_data{:, col}) || islogical(test_data{:, col})
        minValue = min(test_data{:, col});
        maxValue = max(test_data{:, col});
        normalized_test_data{:, col} = (test_data{:, col} - minValue) / (maxValue - minValue);
    end
end

% 使用训练集的聚类中心对测试数据进行类别判断
test_features = normalized_test_data{:, selected_features};
[~, test_cluster_idx] = pdist2(centroids, test_features, 'euclidean', 'Smallest', 1);

%% 11 - 预测和评估
% 对每个测试样本使用对应类别的模型进行预测
test_power_pred_svr = zeros(size(test_features,1), 1);
test_power_pred_bp = zeros(size(test_features,1), 1);

for k = 1:optimal_k
    cluster_samples = test_cluster_idx == k;
    if any(cluster_samples)
        test_power_pred_svr(cluster_samples) = predict(svr_model, test_features(cluster_samples, :));
        test_power_pred_bp(cluster_samples) = net(test_features(cluster_samples, :)')';
    end
end

% 反归一化预测结果
min_power = min(test_data{:, end});
max_power = max(test_data{:, end});

test_power_actual = test_data{:, end};
test_power_pred_svr = test_power_pred_svr * (max_power - min_power) + min_power;
test_power_pred_bp = test_power_pred_bp * (max_power - min_power) + min_power;

% 计算测试集评估指标
test_mae_svr = mean(abs(test_power_pred_svr - test_power_actual));
test_rmse_svr = sqrt(mean((test_power_pred_svr - test_power_actual).^2));
test_r2_svr = 1 - sum((test_power_actual - test_power_pred_svr).^2) / sum((test_power_actual - mean(test_power_actual)).^2);

test_mae_bp = mean(abs(test_power_pred_bp - test_power_actual));
test_rmse_bp = sqrt(mean((test_power_pred_bp - test_power_actual).^2));
test_r2_bp = 1 - sum((test_power_actual - test_power_pred_bp).^2) / sum((test_power_actual - mean(test_power_actual)).^2);

% 显示测试结果
disp('测试集评估结果:');
disp(table(test_mae_svr, test_rmse_svr, test_r2_svr, test_mae_bp, test_rmse_bp, test_r2_bp, ...
           'VariableNames', {'SVR_MAE', 'SVR_RMSE', 'SVR_R2', 'BP_MAE', 'BP_RMSE', 'BP_R2'}));

% 可视化测试集预测结果
figure;
plot(test_power_actual, 'b', 'DisplayName', '实际值');
hold on;
plot(test_power_pred_svr, 'r', 'DisplayName', 'SVR预测');
plot(test_power_pred_bp, 'g', 'DisplayName', 'BP神经网络预测');
xlabel('样本');
ylabel('风电功率 (mW)');
title('测试集预测结果比较');
legend;
grid on;
hold off;

% 添加文本注释显示评估指标
text(0.5, max(test_power_actual) * 0.9, ['SVR MAE: ', num2str(test_mae_svr, '%.2f')], 'Color', 'r');
text(0.5, max(test_power_actual) * 0.85, ['SVR RMSE: ', num2str(test_rmse_svr, '%.2f')], 'Color', 'r');
text(0.5, max(test_power_actual) * 0.8, ['SVR R2: ', num2str(test_r2_svr, '%.2f')], 'Color', 'r');
text(0.5, max(test_power_actual) * 0.75, ['BP MAE: ', num2str(test_mae_bp, '%.2f')], 'Color', 'g');
text(0.5, max(test_power_actual) * 0.7, ['BP RMSE: ', num2str(test_rmse_bp, '%.2f')], 'Color', 'g');
text(0.5, max(test_power_actual) * 0.65, ['BP R2: ', num2str(test_r2_bp, '%.2f')], 'Color', 'g');