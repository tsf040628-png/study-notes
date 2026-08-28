%% 风电数据实验
clc;
clear all;
close all;
%% ==================== 实验步骤1：数据预处理 ====================
%% 1 - 读取数据
disp('===== 数据预处理 =====');
data_ori = readtable('任务2-风电数据仿真实验数据.xlsx', 'PreserveVariableNames', true);
data_ori = data_ori(:, 8:end); % 选择第8列及以后的数据
disp(['原始数据大小: ', num2str(size(data_ori, 1)), 'x', num2str(size(data_ori, 2))]);

%% 2 - 缺失值与异常值处理
% 1. 向前填充缺失值
data_firpre = fillmissing(data_ori, 'previous');
disp('缺失值处理完成');

% 2. 处理功率列中的负值异常
power_column = data_firpre{:,6};
for i = 1:length(power_column) 
    if power_column(i) < 0
        valid_values = [];
        if i > 1 && power_column(i - 1) >= 0
            valid_values = [valid_values; power_column(i - 1)];
        end
        if i < length(power_column) && power_column(i + 1) >= 0
            valid_values = [valid_values; power_column(i + 1)];
        end
        if ~isempty(valid_values)
            power_column(i) = mean(valid_values);
        else
            power_column(i) = 0; % 如果没有有效邻居，设为0
        end
    end
end
data_firpre{:, 6} = power_column;
data = data_firpre;
disp('异常值处理完成');

%% 3 - 划分数据集
points_per_day = 96;
total_days = floor(height(data) / points_per_day);
train_days = floor(total_days * 0.8);
test_days = total_days - train_days;
splitPoint = train_days * points_per_day;

train_data = data(1:splitPoint, :);
test_data = data(splitPoint + 1:end, :);

disp(['训练集大小: ', num2str(size(train_data, 1)), 'x', num2str(size(train_data, 2))]);
disp(['测试集大小: ', num2str(size(test_data, 1)), 'x', num2str(size(test_data, 2))]);
disp(['训练集天数: ', num2str(train_days)]);
disp(['测试集天数: ', num2str(test_days)]);

%% 4 - 数据归一化
% 训练集归一化
normalizedtrain_data = train_data;
train_min = zeros(1, width(train_data));
train_max = zeros(1, width(train_data));

for col = 1:width(train_data)
    if isnumeric(train_data{:, col})
        train_min(col) = min(train_data{:, col});
        train_max(col) = max(train_data{:, col});
        normalizedtrain_data{:, col} = (train_data{:, col} - train_min(col)) / (train_max(col) - train_min(col));
    end
end
disp('训练集归一化完成');

% 测试集归一化(使用训练集的min-max)
normalized_test_data = test_data;
for col = 1:width(test_data)
    if isnumeric(test_data{:, col})
        normalized_test_data{:, col} = (test_data{:, col} - train_min(col)) / (train_max(col) - train_min(col));
    end
end
disp('测试集归一化完成');

%% ==================== 实验步骤2：特征分析 ====================
disp('===== 特征分析 =====');
wind_speed = train_data{:, 1};
wind_direction = train_data{:, 2};
wind_power = train_data{:, end};

%% 特征可视化 - 合并图
figure('Position', [100, 100, 1400, 600], 'Name', '特征分析');

% 1. 风速功率散点图
subplot(2, 2, 1);
scatter(wind_speed, wind_power, 10, 'filled');
xlabel('风速 (m/s)');
ylabel('风电功率 (mW)');
title('(a) 风速-功率关系');
grid on;

% 2. 风速频率直方图
subplot(2, 2, 2);
histogram(wind_speed, 20, 'FaceColor', [0.2 0.6 0.8]);
xlabel('风速 (m/s)');
ylabel('频率');
title('(b) 风速分布');
grid on;

% 3. 风向功率散点图
subplot(2, 2, 3);
scatter(wind_direction, wind_power, 10, 'filled');
xlabel('风向 (度)');
ylabel('风电功率 (mW)');
title('(c) 风向-功率关系');
grid on;

% 4. 风向玫瑰图
subplot(2, 2, 4);
numDirections = 36;
windDirectionBins = linspace(0, 360, numDirections + 1);
windDirectionCounts = histcounts(wind_direction, windDirectionBins);
windDirectionAngles = windDirectionBins(1:end-1) + diff(windDirectionBins)/2;
polarplot(deg2rad([windDirectionAngles windDirectionAngles(1)]), ...
          [windDirectionCounts windDirectionCounts(1)], 'LineWidth', 2);
title('(d) 风向玫瑰图');

%% 统计特征表 - 命令行显示
disp('===== 统计特征 =====');
stats = zeros(6, 3);
for col = 1:6
    data_fea = train_data{:, col};
    stats(col, 1) = mean(data_fea);
    stats(col, 2) = std(data_fea);
    stats(col, 3) = range(data_fea);
end

% 创建表格显示
varNames = train_data.Properties.VariableNames(1:6);
rowNames = varNames;
colNames = {'均值', '标准差', '极差'};
statsTable = array2table(stats, 'RowNames', rowNames, 'VariableNames', colNames);
disp(statsTable);

%% ==================== 实验步骤3：聚类分析 ====================
disp('===== 聚类分析 =====');
%% 5 - DBSCAN聚类去异常值
dbscan_data = [normalizedtrain_data{:, 1}, normalizedtrain_data{:, end}];
epsilon = 0.1;
minPts = 200;
clusterIndices = dbscan(dbscan_data, epsilon, minPts);

figure('Position', [100, 100, 1200, 500], 'Name', 'DBSCAN聚类');
% DBSCAN聚类结果
subplot(1, 2, 1);
gscatter(dbscan_data(:,1), dbscan_data(:,2), clusterIndices, ...
         [0 0.5 1; 1 0.5 0; 0.5 0 0.5; 0 0.8 0], '.', 15);
xlabel('归一化风速');
ylabel('归一化功率');
title('(a) DBSCAN聚类结果');
grid on;

% 去除噪声点后的数据
validPoints = clusterIndices ~= -1;
cleaned_data = normalizedtrain_data(validPoints, :);

subplot(1, 2, 2);
scatter(cleaned_data{:, 1}, cleaned_data{:, end}, 10, 'filled');
xlabel('归一化风速');
ylabel('归一化功率');
title('(b) 清洗后数据分布');
grid on;
disp(['DBSCAN去除异常值数量: ', num2str(sum(clusterIndices == -1))]);

%% 6 - 相关性分析
corrMatrix = corr(cleaned_data{:, 1:end});

figure('Position', [100, 100, 800, 700], 'Name', '相关性分析');
heatmap(cleaned_data.Properties.VariableNames(1:end), ...
        cleaned_data.Properties.VariableNames(1:end), ...
        corrMatrix, 'Colormap', parula);
title('特征相关性热力图');

% 筛选与功率相关性绝对值大于0.2的特征
power_corr = abs(corrMatrix(:, end));
selected_features = power_corr > 0.2;
selected_features(end) = false;
disp('筛选后的特征:');
disp(cleaned_data.Properties.VariableNames(selected_features));

%% 7 - K-means聚类
features_for_clustering = cleaned_data{:, selected_features};

% 肘部法确定最佳聚类数
max_clusters = 10;
sum_of_squared_distances = zeros(max_clusters, 1);
silhouette_avg = zeros(max_clusters, 1);

for k = 1:max_clusters
    [idx, ~, sumd] = kmeans(features_for_clustering, k, 'Replicates', 10);
    sum_of_squared_distances(k) = sum(sumd);
    
    if k > 1
        silhouette_avg(k) = mean(silhouette(features_for_clustering, idx));
    end
end

figure('Position', [100, 100, 1200, 500], 'Name', 'K-means聚类');
% 肘部法
subplot(1, 2, 1);
plot(1:max_clusters, sum_of_squared_distances, '-o', 'LineWidth', 2);
xlabel('聚类数 k');
ylabel('误差平方和 (SSE)');
title('(a) 肘部法确定最佳聚类数');
grid on;

% 轮廓系数
subplot(1, 2, 2);
plot(2:max_clusters, silhouette_avg(2:end), '-o', 'LineWidth', 2);
xlabel('聚类数 k');
ylabel('平均轮廓系数');
title('(b) 轮廓系数分析');
grid on;

% 根据分析选择最佳聚类数
optimal_k = 4;
[idx, centroids] = kmeans(features_for_clustering, optimal_k, 'Replicates', 10);

% 可视化聚类结果
figure('Position', [100, 100, 1000, 800], 'Name', 'K-means聚类结果');
colors = lines(optimal_k);

% 风速-功率分布
subplot(2, 2, 1);
for k = 1:optimal_k
    scatter(cleaned_data{idx==k, 1}, cleaned_data{idx==k, end}, 10, colors(k,:), 'filled');
    hold on;
end
xlabel('归一化风速');
ylabel('归一化功率');
title('(a) 风速-功率聚类分布');
grid on;
legend(arrayfun(@(k) sprintf('类别%d', k), 1:optimal_k, 'UniformOutput', false));

% 风速分布
subplot(2, 2, 2);
for k = 1:optimal_k
    histogram(cleaned_data{idx==k, 1}, 20, 'FaceColor', colors(k,:), 'FaceAlpha', 0.6);
    hold on;
end
xlabel('归一化风速');
ylabel('频率');
title('(b) 各类风速分布');
grid on;
legend(arrayfun(@(k) sprintf('类别%d', k), 1:optimal_k, 'UniformOutput', false));

% 温度-功率分布
subplot(2, 2, 3);
temp_col = find(strcmp(cleaned_data.Properties.VariableNames, '温度'));
for k = 1:optimal_k
    scatter(cleaned_data{idx==k, temp_col}, cleaned_data{idx==k, end}, 10, colors(k,:), 'filled');
    hold on;
end
xlabel('归一化温度');
ylabel('归一化功率');
title('(c) 温度-功率聚类分布');
grid on;

% 各类样本数量
subplot(2, 2, 4);
counts = histcounts(idx, 1:optimal_k+1);
bar(1:optimal_k, counts, 'FaceColor', 'flat');
for k = 1:optimal_k
    bar(k, counts(k), 'FaceColor', colors(k,:));
    hold on;
end
xlabel('类别');
ylabel('样本数');
title('(d) 各类样本数量');
grid on;

%% ==================== 实验步骤4：预测模型 ====================
disp('===== 预测模型 =====');
%% 8 - 准备训练数据
X = features_for_clustering;
y = cleaned_data{:, end};

% 划分训练集和验证集
cv = cvpartition(size(X,1), 'HoldOut', 0.2);
X_train = X(cv.training,:);
y_train = y(cv.training,:);
X_val = X(cv.test,:);
y_val = y(cv.test,:);

%% 9 - 支持向量机回归 (SVR)
disp('训练SVR模型...');
svr_model = fitrsvm(X_train, y_train, ...
                   'KernelFunction', 'rbf', ...
                   'Standardize', true, ...
                   'KernelScale', 'auto', ...
                   'BoxConstraint', 1);
y_pred_svr = predict(svr_model, X_val);

% 计算评估指标
mae_svr = mean(abs(y_pred_svr - y_val));
rmse_svr = sqrt(mean((y_pred_svr - y_val).^2));
r2_svr = 1 - sum((y_val - y_pred_svr).^2)/sum((y_val - mean(y_val)).^2);

%% 10 - BP神经网络
disp('训练BP神经网络...');
net = feedforwardnet([20, 20], 'trainlm'); % 两个隐藏层，15和10个神经元
net.trainParam.epochs = 500;
net.trainParam.max_fail = 20;
net.trainParam.showWindow = false;
net.divideParam.trainRatio = 0.8;
net.divideParam.valRatio = 0.2;
net.divideParam.testRatio = 0;

% 训练网络
[net, tr] = train(net, X_train', y_train');

% 预测
y_pred_bp = net(X_val')';

% 计算评估指标
mae_bp = mean(abs(y_pred_bp - y_val));
rmse_bp = sqrt(mean((y_pred_bp - y_val).^2));
r2_bp = 1 - sum((y_val - y_pred_bp).^2)/sum((y_val - mean(y_val)).^2);

%% 11 - 验证集结果可视化
figure('Position', [100, 100, 1200, 600], 'Name', '验证集预测结果');
subplot(2, 1, 1);
plot(y_val, 'b', 'LineWidth', 1.5, 'DisplayName', '实际值');
hold on;
plot(y_pred_svr, 'r', 'LineWidth', 1, 'DisplayName', 'SVR预测');
plot(y_pred_bp, 'g', 'LineWidth', 1, 'DisplayName', 'BP神经网络预测');
xlabel('样本');
ylabel('归一化功率');
title('(a) 预测结果对比');
legend('Location', 'best');
grid on;

% 残差图
subplot(2, 1, 2);
plot(y_val - y_pred_svr, 'r', 'DisplayName', 'SVR残差');
hold on;
plot(y_val - y_pred_bp, 'g', 'DisplayName', 'BP残差');
xlabel('样本');
ylabel('残差');
title('(b) 预测残差');
legend('Location', 'best');
grid on;

% 显示评估结果
disp('验证集评估结果:');
disp(table(mae_svr, rmse_svr, r2_svr, ...
           mae_bp, rmse_bp, r2_bp, ...
           'VariableNames', {'SVR_MAE', 'SVR_RMSE', 'SVR_R2', ...
                            'BP_MAE', 'BP_RMSE', 'BP_R2'}));

%% 12 - 测试集预测
disp('===== 测试集预测 =====');
% 对测试数据进行类别判断
test_features = normalized_test_data{:, selected_features};
[~, test_cluster_idx] = pdist2(centroids, test_features, 'euclidean', 'Smallest', 1);

% 初始化预测结果
test_power_pred_svr = zeros(size(test_features,1), 1);
test_power_pred_bp = zeros(size(test_features,1), 1);

% 对每个类别分别预测
for k = 1:optimal_k
    cluster_samples = test_cluster_idx == k;
    if any(cluster_samples)
        % SVR预测
        test_power_pred_svr(cluster_samples) = predict(svr_model, test_features(cluster_samples, :));
        
        % BP神经网络预测
        test_power_pred_bp(cluster_samples) = net(test_features(cluster_samples, :)')';
    end
end

% 反归一化
test_power_actual = test_data{:, end};
test_power_pred_svr = test_power_pred_svr * (train_max(end) - train_min(end)) + train_min(end);
test_power_pred_bp = test_power_pred_bp * (train_max(end) - train_min(end)) + train_min(end);

% 计算测试集评估指标
test_mae_svr = mean(abs(test_power_pred_svr - test_power_actual));
test_rmse_svr = sqrt(mean((test_power_pred_svr - test_power_actual).^2));
test_r2_svr = 1 - sum((test_power_actual - test_power_pred_svr).^2)/sum((test_power_actual - mean(test_power_actual)).^2);

test_mae_bp = mean(abs(test_power_pred_bp - test_power_actual));
test_rmse_bp = sqrt(mean((test_power_pred_bp - test_power_actual).^2));
test_r2_bp = 1 - sum((test_power_actual - test_power_pred_bp).^2)/sum((test_power_actual - mean(test_power_actual)).^2);

% 显示测试结果
disp('测试集评估结果:');
disp(table(test_mae_svr, test_rmse_svr, test_r2_svr, ...
           test_mae_bp, test_rmse_bp, test_r2_bp, ...
           'VariableNames', {'SVR_MAE', 'SVR_RMSE', 'SVR_R2', ...
                            'BP_MAE', 'BP_RMSE', 'BP_R2'}));

%% 13 - 测试集结果可视化
figure('Position', [100, 100, 1400, 600], 'Name', '测试集预测结果');

% 预测结果对比
subplot(1, 2, 1);
plot(test_power_actual, 'b', 'LineWidth', 1.5, 'DisplayName', '实际值');
hold on;
plot(test_power_pred_svr, 'r', 'LineWidth', 1, 'DisplayName', 'SVR预测');
plot(test_power_pred_bp, 'g', 'LineWidth', 1, 'DisplayName', 'BP神经网络预测');
xlabel('样本');
ylabel('风电功率 (mW)');
title('(a) 预测结果对比');
legend('Location', 'best');
grid on;

% 残差分析
subplot(1, 2, 2);
scatter(test_power_actual, test_power_pred_svr, 20, 'r', 'DisplayName', 'SVR');
hold on;
scatter(test_power_actual, test_power_pred_bp, 20, 'g', 'DisplayName', 'BP');
plot([min(test_power_actual) max(test_power_actual)], [min(test_power_actual) max(test_power_actual)], 'k--');
xlabel('实际功率 (mW)');
ylabel('预测功率 (mW)');
title('(b) 实际vs预测散点图');
legend('Location', 'best');
grid on;

%% 14 - 误差来源分析
disp('===== 误差来源分析 =====');
% 计算各类模型的绝对误差
abs_err_svr = abs(test_power_pred_svr - test_power_actual);
abs_err_bp = abs(test_power_pred_bp - test_power_actual);

% 按风速区间分析误差
wind_speed_test = test_data{:, 1};
speed_bins = 0:2:20;
speed_labels = arrayfun(@(x) sprintf('%d-%d', x, x+2), speed_bins(1:end-1), 'UniformOutput', false);
[~, speed_groups] = histc(wind_speed_test, speed_bins);

% 移除无效数据
valid_idx = speed_groups > 0 & speed_groups <= length(speed_labels);
speed_groups = speed_groups(valid_idx);
abs_err_svr = abs_err_svr(valid_idx);
abs_err_bp = abs_err_bp(valid_idx);

% 计算各风速区间的平均绝对误差
mean_err_svr = accumarray(speed_groups, abs_err_svr, [], @mean);
mean_err_bp = accumarray(speed_groups, abs_err_bp, [], @mean);

figure('Position', [100, 100, 1400, 600], 'Name', '误差分析');

%风速区间平均误差柱状图
bar([mean_err_svr, mean_err_bp], 'grouped');
set(gca, 'XTickLabel', speed_labels);
xlabel('风速区间 (m/s)');
ylabel('平均绝对误差 (mW)');
title('(a) 不同风速区间的平均预测误差');
legend('SVR', 'BP神经网络');
grid on;