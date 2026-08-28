%% 风电数据实验分析完整代码（修正版）
clc;
clear;
close all;
warning('off', 'all');

%% 1. 初始化结果保存文件夹
results_dir = 'results_figures';
if ~exist(results_dir, 'dir')
    mkdir(results_dir);
    disp(['创建结果文件夹: ', results_dir]);
end

%% ==================== 数据预处理 ====================
%% 1.1 数据读取
disp('===== 数据预处理 =====');
data_ori = readtable('任务2-风电数据仿真实验数据.xlsx', 'PreserveVariableNames', true);
data_ori = data_ori(:, 8:end); % 选择第8列及以后的数据
disp(['原始数据大小: ', num2str(size(data_ori, 1)), 'x', num2str(size(data_ori, 2))]);

%% 1.2 缺失值处理
data_filled = fillmissing(data_ori, 'previous');
disp('缺失值处理完成');

%% 1.3 异常值处理
power_col = data_filled{:,6};
for i = 1:length(power_col) 
    if power_col(i) < 0
        neighbors = [];
        if i > 1 && power_col(i-1) >= 0
            neighbors = [neighbors; power_col(i-1)];
        end
        if i < length(power_col) && power_col(i+1) >= 0
            neighbors = [neighbors; power_col(i+1)];
        end
        power_col(i) = ~isempty(neighbors) * mean(neighbors);
    end
end
data_filled{:,6} = power_col;
data = data_filled;
disp('异常值处理完成');

%% 1.4 数据划分
points_per_day = 96;
total_days = floor(height(data)/points_per_day);
train_days = floor(total_days*0.8);
splitPoint = train_days*points_per_day;

train_data = data(1:splitPoint, :);
test_data = data(splitPoint+1:end, :);

disp(['训练集: ', num2str(size(train_data,1)), 'x', num2str(size(train_data,2))]);
disp(['测试集: ', num2str(size(test_data,1)), 'x', num2str(size(test_data,2))]);

%% 1.5 数据标准化
[train_zscore, mu, sigma] = zscore(train_data{:,1:end-1});
train_zscore = [train_zscore train_data{:,end}]; % 保持目标变量不标准化
test_zscore = (test_data{:,1:end-1}-mu)./sigma;
test_zscore = [test_zscore test_data{:,end}];

disp('Z-score标准化完成');

%% ==================== 特征分析 ====================
disp('===== 特征分析 =====');
%% 2.1 特征可视化
fig1 = figure('Position', [100, 100, 1400, 600]);
% 风速-功率关系
subplot(2,2,1);
scatter(train_data{:,1}, train_data{:,end}, 10, 'filled');
xlabel('风速 (m/s)'); ylabel('功率 (mW)'); title('(a) 风速-功率关系');
grid on;

% 风速分布
subplot(2,2,2);
histogram(train_data{:,1}, 20, 'FaceColor', [0.2 0.6 0.8]);
xlabel('风速 (m/s)'); ylabel('频率'); title('(b) 风速分布');
grid on;

% 风向-功率关系
subplot(2,2,3);
scatter(train_data{:,2}, train_data{:,end}, 10, 'filled');
xlabel('风向 (度)'); ylabel('功率 (mW)'); title('(c) 风向-功率关系');
grid on;

% 风向玫瑰图
subplot(2,2,4);
polarhistogram(deg2rad(train_data{:,2}), 36, 'FaceColor', [0.5 0.8 0.2]);
title('(d) 风向玫瑰图');

% 保存特征分析图
saveas(fig1, fullfile(results_dir, '1_特征分析.png'));
savefig(fig1, fullfile(results_dir, '1_特征分析.fig'));
close(fig1);
disp('--> 特征分析图已保存');

%% 2.2 统计特征
stats = table();
for col = 1:width(train_data)
    if isnumeric(train_data{:,col})
        stats.(train_data.Properties.VariableNames{col}) = [...
            mean(train_data{:,col});
            std(train_data{:,col});
            range(train_data{:,col})];
    end
end
stats.Properties.RowNames = {'均值', '标准差', '极差'};
disp(stats);
writetable(stats, fullfile(results_dir, '2_统计特征.csv'), 'WriteRowNames',true);
disp('--> 统计特征表已保存');

%% ==================== 聚类分析 ====================
disp('===== 聚类分析 =====');
%% 3.1 DBSCAN聚类
fig2 = figure('Position', [100, 100, 1200, 500]);
[clusterIdx, ~] = dbscan(train_zscore(:,[1 end]), 0.1, 200);

% 聚类结果
subplot(1,2,1);
gscatter(train_zscore(:,1), train_zscore(:,end), clusterIdx, ...
         [0 0.5 1; 1 0.5 0; 0.5 0 0.5], '.', 15);
xlabel('标准化风速'); ylabel('标准化功率'); title('(a) DBSCAN聚类结果');
grid on;

% 清洗后数据
clean_data = train_zscore(clusterIdx ~= -1, :);
subplot(1,2,2);
scatter(clean_data(:,1), clean_data(:,end), 10, 'filled');
xlabel('标准化风速'); ylabel('标准化功率'); title('(b) 清洗后数据分布');
grid on;

saveas(fig2, fullfile(results_dir, '3_DBSCAN聚类.png'));
savefig(fig2, fullfile(results_dir, '3_DBSCAN聚类.fig'));
close(fig2);
disp(['--> 去除异常值: ', num2str(sum(clusterIdx == -1))]);

%% 3.2 相关性分析
fig3 = figure('Position', [100, 100, 800, 700]);
corrMat = corr(clean_data);
heatmap(corrMat, 'Colormap', parula);
title('特征相关性热力图');

saveas(fig3, fullfile(results_dir, '4_相关性分析.png'));
savefig(fig3, fullfile(results_dir, '4_相关性分析.fig'));
close(fig3);
disp('--> 相关性分析图已保存');

% 特征选择
corr_thresh = 0.2;
sel_features = abs(corrMat(:,end)) > corr_thresh;
sel_features(end) = false; % 排除目标变量
disp('选择特征:');
disp(train_data.Properties.VariableNames(sel_features));

%% 3.3 K-means聚类
X = clean_data(:,sel_features);

% 确定最佳聚类数
fig4 = figure('Position', [100, 100, 1200, 500]);
max_k = 10;
wss = zeros(max_k,1);
for i = 1:max_k
    [~,~,sumd] = kmeans(X,i,'Replicates',3);
    wss(i) = sum(sumd);
end

% 肘部法确定最佳聚类数
plot(1:max_k, wss, '-o');
xlabel('聚类数 k'); ylabel('误差平方和 (SSE)'); title('肘部法确定最佳聚类数');
grid on;

% 自动确定最佳聚类数（修正部分）
diff_wss = diff(wss);
[~, best_k] = max(abs(diff_wss(1:end-1) - diff_wss(2:end)));
best_k = best_k + 1; % 调整为实际聚类数

saveas(fig4, fullfile(results_dir, '5_最佳聚类数.png'));
savefig(fig4, fullfile(results_dir, '5_最佳聚类数.fig'));
close(fig4);
disp(['--> 最佳聚类数: ', num2str(best_k)]); % 确保best_k是数值

% 执行聚类
[idx, C] = kmeans(X, best_k, 'Replicates', 10);

% 可视化聚类结果
fig5 = figure('Position', [100, 100, 1000, 800]);
colors = lines(best_k);
    
% 特征1 vs 功率
subplot(2,2,1);
for i = 1:best_k
    scatter(X(idx==i,1), X(idx==i,end), 10, colors(i,:), 'filled');
    hold on;
end
scatter(C(:,1), C(:,end), 100, 'k', 'x', 'LineWidth',2);
xlabel('特征1'); ylabel('功率'); title('(a) 特征1-功率分布');
legend(arrayfun(@(x)sprintf('类%d',x),1:best_k,'UniformOutput',false));
grid on;
    
% 特征1分布
subplot(2,2,2);
for i = 1:best_k
    histogram(X(idx==i,1), 20, 'FaceColor', colors(i,:), 'FaceAlpha',0.6);
    hold on;
end
xlabel('特征1'); ylabel('频率'); title('(b) 各类特征1分布');
grid on;
    
% 特征2 vs 功率
if size(X,2) > 2
    subplot(2,2,3);
    for i = 1:best_k
        scatter(X(idx==i,2), X(idx==i,end), 10, colors(i,:), 'filled');
        hold on;
    end
    scatter(C(:,2), C(:,end), 100, 'k', 'x', 'LineWidth',2);
    xlabel('特征2'); ylabel('功率'); title('(c) 特征2-功率分布');
    grid on;
end
    
% 各类样本数
subplot(2,2,4);
counts = histcounts(idx, 1:best_k+1);
bar(1:best_k, counts, 'FaceColor','flat');
for i = 1:best_k
    bar(i, counts(i), 'FaceColor', colors(i,:));
    hold on;
end
xlabel('类别'); ylabel('样本数'); title('(d) 各类样本数量');
grid on;

saveas(fig5, fullfile(results_dir, '6_K-means聚类结果.png'));
savefig(fig5, fullfile(results_dir, '6_K-means聚类结果.fig'));
close(fig5);
disp('--> K-means聚类完成');

%% ==================== 预测模型 ====================
disp('===== 预测模型 =====');
%% 4.1 数据准备
y = clean_data(:,end);
cv = cvpartition(size(X,1), 'HoldOut', 0.2);
X_train = X(cv.training,:); y_train = y(cv.training);
X_val = X(cv.test,:); y_val = y(cv.test);

%% 4.2 SVR模型
disp('训练SVR模型...');
svr_model = fitrsvm(X_train, y_train, ...
                   'KernelFunction','rbf', ...
                   'Standardize',false);
y_pred_svr = predict(svr_model, X_val);

% 评估指标
svr_mae = mean(abs(y_pred_svr - y_val));
svr_rmse = sqrt(mean((y_pred_svr - y_val).^2));
svr_r2 = 1 - sum((y_val-y_pred_svr).^2)/sum((y_val-mean(y_val)).^2);

disp('SVR验证集性能:');
disp(table(svr_mae, svr_rmse, svr_r2, 'VariableNames', {'MAE','RMSE','R2'}));

%% 4.3 BP神经网络
disp('训练BP神经网络...');
net = fitnet([20 15], 'trainlm');
net.trainParam.epochs = 500;
net.trainParam.showWindow = false;
[net, tr] = train(net, X_train', y_train');
y_pred_bp = net(X_val')';

% 评估指标
bp_mae = mean(abs(y_pred_bp - y_val));
bp_rmse = sqrt(mean((y_pred_bp - y_val).^2));
bp_r2 = 1 - sum((y_val-y_pred_bp).^2)/sum((y_val-mean(y_val)).^2);

disp('BP神经网络验证集性能:');
disp(table(bp_mae, bp_rmse, bp_r2, 'VariableNames', {'MAE','RMSE','R2'}));

%% 4.4 验证集结果可视化
fig6 = figure('Position', [100, 100, 1200, 600]);
subplot(2,1,1);
plot(y_val, 'b', 'LineWidth',1.5, 'DisplayName','实际值');
hold on;
plot(y_pred_svr, 'r', 'LineWidth',1, 'DisplayName','SVR预测');
plot(y_pred_bp, 'g', 'LineWidth',1, 'DisplayName','BP预测');
xlabel('样本'); ylabel('标准化功率'); title('(a) 预测结果对比');
legend('Location','best'); grid on;
    
subplot(2,1,2);
plot(y_val-y_pred_svr, 'r', 'DisplayName','SVR残差');
hold on;
plot(y_val-y_pred_bp, 'g', 'DisplayName','BP残差');
xlabel('样本'); ylabel('残差'); title('(b) 预测残差');
legend('Location','best'); grid on;

saveas(fig6, fullfile(results_dir, '7_验证集预测结果.png'));
savefig(fig6, fullfile(results_dir, '7_验证集预测结果.fig'));
close(fig6);
disp('--> 验证集结果已保存');

%% 4.5 测试集预测
% 测试集聚类分配
[~, test_idx] = pdist2(C, test_zscore(:,sel_features), 'euclidean', 'Smallest', 1);

% 初始化预测结果
test_pred_svr = zeros(size(test_zscore,1),1);
test_pred_bp = zeros(size(test_zscore,1),1);

% 按聚类预测
for k = 1:best_k
    cluster_mask = test_idx == k;
    if any(cluster_mask)
        test_pred_svr(cluster_mask) = predict(svr_model, test_zscore(cluster_mask, sel_features));
        test_pred_bp(cluster_mask) = net(test_zscore(cluster_mask, sel_features)')';
    end
end

% 反标准化功率预测
test_actual = test_data{:,end};
test_pred_svr = test_pred_svr * sigma(end) + mu(end);
test_pred_bp = test_pred_bp * sigma(end) + mu(end);

% 评估测试集
test_svr_mae = mean(abs(test_pred_svr - test_actual));
test_svr_rmse = sqrt(mean((test_pred_svr - test_actual).^2));
test_svr_r2 = 1 - sum((test_actual-test_pred_svr).^2)/sum((test_actual-mean(test_actual)).^2);

test_bp_mae = mean(abs(test_pred_bp - test_actual));
test_bp_rmse = sqrt(mean((test_pred_bp - test_actual).^2));
test_bp_r2 = 1 - sum((test_actual-test_pred_bp).^2)/sum((test_actual-mean(test_actual)).^2);

% 保存评估结果
results = table([svr_mae; bp_mae], [svr_rmse; bp_rmse], [svr_r2; bp_r2], ...
                [test_svr_mae; test_bp_mae], [test_svr_rmse; test_bp_rmse], [test_svr_r2; test_bp_r2], ...
                'VariableNames', {'验证集_MAE','验证集_RMSE','验证集_R2', ...
                                 '测试集_MAE','测试集_RMSE','测试集_R2'}, ...
                'RowNames', {'SVR','BP神经网络'});
writetable(results, fullfile(results_dir, '8_评估结果.csv'), 'WriteRowNames',true);
disp('--> 评估结果已保存');

%% 4.6 测试集可视化
fig7 = figure('Position', [100, 100, 1400, 600]);
subplot(1,2,1);
plot(test_actual, 'b', 'LineWidth',1.5, 'DisplayName','实际值');
hold on;
plot(test_pred_svr, 'r', 'LineWidth',1, 'DisplayName','SVR预测');
plot(test_pred_bp, 'g', 'LineWidth',1, 'DisplayName','BP预测');
xlabel('样本'); ylabel('功率 (mW)'); title('(a) 测试集预测结果');
legend('Location','best'); grid on;
    
subplot(1,2,2);
scatter(test_actual, test_pred_svr, 20, 'r', 'DisplayName','SVR');
hold on;
scatter(test_actual, test_pred_bp, 20, 'g', 'DisplayName','BP');
plot([min(test_actual) max(test_actual)], [min(test_actual) max(test_actual)], 'k--');
xlabel('实际功率 (mW)'); ylabel('预测功率 (mW)'); title('(b) 实际vs预测');
legend('Location','best'); grid on;

saveas(fig7, fullfile(results_dir, '9_测试集预测结果.png'));
savefig(fig7, fullfile(results_dir, '9_测试集预测结果.fig'));
close(fig7);
disp('--> 测试集结果已保存');

%% 4.7 误差分析
fig8 = figure('Position', [100, 100, 1400, 600]);
err_svr = abs(test_pred_svr - test_actual);
err_bp = abs(test_pred_bp - test_actual);
    
% 按功率区间分析
power_bins = linspace(min(test_actual), max(test_actual), 6);
[~,bin] = histc(test_actual, power_bins);
valid = bin > 0 & bin <= length(power_bins)-1;
    
mean_svr = accumarray(bin(valid), err_svr(valid), [], @mean);
mean_bp = accumarray(bin(valid), err_bp(valid), [], @mean);
    
bar([mean_svr, mean_bp], 'grouped');
set(gca, 'XTickLabel', arrayfun(@(i)sprintf('%.1f-%.1f',power_bins(i),power_bins(i+1)),...
          1:length(power_bins)-1, 'UniformOutput',false));
xlabel('功率区间 (mW)'); ylabel('平均绝对误差 (mW)');
title('不同功率区间的预测误差');
legend('SVR', 'BP神经网络'); grid on;

saveas(fig8, fullfile(results_dir, '10_误差分析.png'));
savefig(fig8, fullfile(results_dir, '10_误差分析.fig'));
close(fig8);
disp('--> 误差分析完成');

%% 5. 实验总结
disp('========================================');
disp('实验成功完成! 所有结果已保存至:');
disp(['    ' fullfile(pwd, results_dir)]);
disp('包含:');
disp('   - 10张分析图表(PNG+FIG格式)');
disp('   - 3个CSV数据文件');
disp('========================================');