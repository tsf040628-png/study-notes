%% 1. 数据加载与预处理
clear; clc; close all;

% 数据存储为ROP_sn.mat，包含95x7的矩阵（前6列为输入，第7列为ROP）
load('ROP_sn.mat');
data = ROP_sn;
X = data(:, 1:6); % 输入： 井深、 钻压、 转速、 扭矩、 泵量、 立压
y = data(:, 7); % 输出： 钻速（ROP）
% --- 定义约束参数 ---
WOBmin = 1; % 钻压下限
WOBmax = 23.14; % 钻压上限
RPMmin = 88; % 转速下限
RPMmax = 102; % 转速上限
Qmin = 15.5; % 泵量下限
Qmax = 18; % 泵量上限
ROPmin = 0; % 最小钻速
ROPmax = 5; % 最大钻速
K = 1657.45; % WOB·RPM 的上限
T = 200; % T_f 的最小阈值
C1 = 2; h = 0.2; % 公式参数
D1 = 0.0162; D2 = 5.59;
a1 = 0.5; a2 = 2.18e-05;
Af = 7.8805e-04;
% --- 输入数据合规性检查（删除越界数据） ---
valid_indices = true(size(X, 1), 1); % 初始化所有数据为有效% 检查 WOB 范围
valid_indices = valid_indices & (X(:,2) >= WOBmin & X(:,2) <= WOBmax);
% 检查 RPM 范围
valid_indices = valid_indices & (X(:,3) >= RPMmin & X(:,3) <= RPMmax);
% 检查泵量 Q 范围
valid_indices = valid_indices & (X(:,5) >= Qmin & X(:,5) <= Qmax);
% 提取合规数据
X_clean = X(valid_indices, :);
y_clean = y(valid_indices);
% 划分训练集和测试集（按原始比例）
train_ratio = 80 / size(X, 1); % 原始训练集比例
num_train = round(train_ratio * size(X_clean, 1));
rng(42); % 设置随机种子保证可重复性
shuffle_idx = randperm(size(X_clean, 1));
X_train = X_clean(shuffle_idx(1:num_train), :);
y_train = y_clean(shuffle_idx(1:num_train));
X_test = X_clean(shuffle_idx(num_train+1:end), :);
y_test = y_clean(shuffle_idx(num_train+1:end));
% --- 模型训练 ---
model = fitlm(X_train, y_train, 'linear');
% --- 预测测试集 ---
y_pred = predict(model, X_test);
% --- 约束处理 ---
% 约束 1： ROP 范围限制（预测后裁剪）
y_pred_clipped = max(min(y_pred, ROPmax), ROPmin);% 约束 2： WOB·RPM < K
WOB_test = X_test(:,2);
RPM_test = X_test(:,3);
valid_WOB_RPM = (WOB_test .* RPM_test < K);
if ~all(valid_WOB_RPM)
fprintf('警告： 测试集中存在 WOB·RPM ≥ K 的数据， 索引： %s\n',
mat2str(find(~valid_WOB_RPM)));
end
% 约束 3： 禁止 WOB 和 RPM 同时取最大值
invalid_indices = (WOB_test == WOBmax) & (RPM_test == RPMmax);
if any(invalid_indices)
fprintf('调整非法组合： 索引%s 的 WOB 和 RPM 同时取最大值\n',
mat2str(find(invalid_indices)));
RPM_test(invalid_indices) = RPMmax - 1;
X_test(:,3) = RPM_test;
y_pred(invalid_indices) = predict(model, X_test(invalid_indices, :));
y_pred_clipped(invalid_indices) = max(min(y_pred(invalid_indices),
ROPmax), ROPmin);
end
% 约束 4： T_f ≥ T
T_f = ((C1/2 + 1) - (C1/2 * h^2 + h)) * (D2 - D1 * WOB_test) ./ Af ./ (a1 *
RPM_test + a2 * RPM_test.^3);
valid_Tf = (T_f >= T);
if ~all(valid_Tf)
fprintf('警告： 测试集中存在 T_f < T 的数据， 索引： %s\n',
mat2str(find(~valid_Tf)));
end
% 最终预测值（结合所有约束）
final_pred = y_pred_clipped;
% 计算测试集 RMSE（仅使用合规数据）
rmse = sqrt(mean((final_pred - y_test).^2));
fprintf('测试集 RMSE: %.4f\n', rmse);% --- 可视化分析 ---
% 创建结果目录
if ~exist('results', 'dir')
mkdir('results');
end
% 1. 预测值与真实值散点图
figure;
scatter(y_test, final_pred, 'filled');
hold on;
plot([min(y_test), max(y_test)], [min(y_test), max(y_test)], 'r--', 'LineWidth',
2);
xlabel('真实钻速 (ROP)');
ylabel('预测钻速 (ROP)');
title(sprintf('预测值与真实值对比 (RMSE = %.4f)', rmse));
grid on;
axis equal;
saveas(gcf, 'results/prediction_vs_actual.png');
% 2. 预测误差分布直方图
errors = final_pred - y_test;
figure;
histogram(errors, 20, 'Normalization', 'pdf');
xlabel('预测误差');
ylabel('概率密度');
title('预测误差分布');
grid on;
saveas(gcf, 'results/error_distribution.png');
% 3. 预测值与真实值的时间序列对比（假设数据按时间顺序）
figure;
plot(y_test, 'b-', 'LineWidth', 1.5);hold on;
plot(final_pred, 'r--', 'LineWidth', 1.5);
legend('真实值', '预测值', 'Location', 'best');
xlabel('样本索引');
ylabel('钻速 (ROP)');
title('预测值与真实值的时间序列对比');
grid on;
saveas(gcf, 'results/time_series_comparison.png');
% 4. 残差分析图
figure;
residuals = y_test - final_pred;
scatter(final_pred, residuals, 'filled');
hold on;
plot([min(final_pred), max(final_pred)], [0, 0], 'r--', 'LineWidth', 2);
xlabel('预测值');
ylabel('残差');
title('残差分析图');
grid on;
saveas(gcf, 'results/residual_analysis.png');
% 5. 约束条件可视化
figure;
subplot(2,2,1);
scatter(WOB_test, RPM_test, 20, final_pred, 'filled');
colorbar;
xlabel('钻压 (WOB)');
ylabel('转速 (RPM)');
title('WOB-RPM 关系与预测 ROP');
hold on;
plot([WOBmin, WOBmax, WOBmax, WOBmin, WOBmin], [RPMmin,
RPMmin, RPMmax, RPMmax, RPMmin], 'k--');rectangle('Position', [WOBmin, RPMmin, WOBmax-WOBmin,
RPMmax-RPMmin], 'EdgeColor', 'k', 'LineStyle', '--');
subplot(2,2,2);
scatter(WOB_test, RPM_test, 20, T_f, 'filled');
colorbar;
xlabel('钻压 (WOB)');
ylabel('转速 (RPM)');
title('WOB-RPM 关系与 T_f 值');
hold on;
plot([WOBmin, WOBmax, WOBmax, WOBmin, WOBmin], [RPMmin,
RPMmin, RPMmax, RPMmax, RPMmin], 'k--');
plot(WOB_test(~valid_Tf), RPM_test(~valid_Tf), 'rx', 'MarkerSize', 10,
'LineWidth', 2);
legend('合规数据', '不合规数据 (T_f < T)', 'Location', 'best');
subplot(2,2,3);
scatter(WOB_test, RPM_test, 20, WOB_test.*RPM_test, 'filled');
colorbar;
xlabel('钻压 (WOB)');
ylabel('转速 (RPM)');
title('WOB-RPM 关系与乘积');
hold on;
plot([WOBmin, WOBmax, WOBmax, WOBmin, WOBmin], [RPMmin,
RPMmin, RPMmax, RPMmax, RPMmin], 'k--');
plot(WOB_test(WOB_test.*RPM_test >= K),
RPM_test(WOB_test.*RPM_test >= K), 'rx', 'MarkerSize', 10, 'LineWidth', 2);
legend('合规数据', '不合规数据 (WOB*RPM ≥ K)', 'Location', 'best');
subplot(2,2,4);
invalid_comb = (WOB_test == WOBmax) & (RPM_test == RPMmax);
scatter(WOB_test, RPM_test, 20, final_pred, 'filled');
colorbar;
xlabel('钻压 (WOB)');
ylabel('转速 (RPM)');title('WOB-RPM 关系与预测 ROP');
hold on;
plot([WOBmin, WOBmax, WOBmax, WOBmin, WOBmin], [RPMmin,
RPMmin, RPMmax, RPMmax, RPMmin], 'k--');
plot(WOB_test(invalid_comb), RPM_test(invalid_comb), 'rx', 'MarkerSize', 10,'LineWidth', 2);
legend('合规数据', '非法组合 (WOB=max & RPM=max)', 'Location', 'best');
saveas(gcf, 'results/constraints_analysis.png');
% 6. 特征重要性分析
figure;
varImp = model.Coefficients;
varImp = varImp{2:end, 1}; % 排除截距项， 并提取数值数据（而不是表格）
[~, idx] = sort(abs(varImp), 'descend');
barh(varImp(idx));
xlabel('系数大小');
ylabel('特征');
title('线性回归模型特征重要性');
set(gca, 'YTickLabel', {'井深', '钻压(WOB)', '转速(RPM)', '扭矩', '泵量(Q)', '立压'});
grid on;
saveas(gcf, 'results/feature_importance.png');
