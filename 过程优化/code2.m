%% 1. 数据加载与预处理
clear; clc; close all;

% 数据存储为ROP_sn.mat，包含95x7的矩阵（前6列为输入参数，第7列为输出参数钻速ROP）
load('ROP_sn.mat');
data = ROP_sn;

% 划分训练集和测试集
train_data = data(1:80, :);
test_data = data(81:95, :);

% 输入参数：井深(m)(1)、钻压WOB(ton)(2)、转速RPM(r/min)(3)、扭矩(kN·m)(4)、泵量Q(L/s)(5)、立压(MPa)(6)
X_train = train_data(:, 1:6);
y_train = train_data(:, 7);
X_test = test_data(:, 1:6);
y_test = test_data(:, 7);

% 保存原始数据用于对比
X_train_raw = X_train;

% 小波滤波去噪（使用dmey小波，2层分解，减轻去噪强度）
wname = 'dmey'; level = 2;
% 调整阈值系数 - 减小该值会减轻去噪强度
threshold_factor = 0.3; 

for i = 1:size(X_train, 2)
    [C, L] = wavedec(X_train(:,i), level, wname);
    
    % 计算每层的阈值（使用调整后的通用阈值策略）
    n = length(X_train(:,i));
    sigma_noise = median(abs(C(L(1)+1:end))) / 0.6745;  % 噪声标准差估计
    % 调整阈值计算，乘以一个小于1的系数减轻去噪强度
    thr = threshold_factor * sigma_noise * sqrt(2 * log(n));
    
    % 正确设置wdencmp的参数
    sorh = 's';  % 软阈值
    keepapp = 1; % 保留近似系数
    
    % 重构信号
    X_train(:,i) = wdencmp('gbl', C, L, wname, level, thr, sorh, keepapp);
end

% 数据归一化（Z-score）
[~, mu, sigma] = zscore(X_train);
X_train = (X_train - mu) ./ sigma;
X_test = (X_test - mu) ./ sigma;

%% 2. 定义约束参数
global WOB_min WOB_max RPM_min RPM_max Q_min Q_max K T Af a1 a2 C1 h D1 D2 ROP_min ROP_max
WOB_min = 1;     WOB_max = 23.14;  % 钻压上下限(ton)
RPM_min = 88;    RPM_max = 102;    % 转速上下限(r/min)
Q_min = 15.5;    Q_max = 18;       % 泵量上下限(L/s)
ROP_min = 0;     ROP_max = 60;     % 钻速上下限(m/h)
K = 1657.45;     T = 200;          % WOB*RPM约束和最低钻头寿命(min)
h = 0;           C1 = 2;           % 钻头磨损系数
a1 = 0.5;        a2 = 2.18e-5;     % 转速系数
Af = 7.8805e-4;  D1 = 0.0162;      % 钻头面积(m^2)和磨损系数
D2 = 5.059;                        % 钻头磨损系数

%% 3. 特征分析
% 计算特征与ROP的相关系数
corr_matrix = corr(X_train, y_train);
disp('特征与ROP的相关系数:');
disp([{'井深','WOB','RPM','扭矩','Q','立压'}' num2cell(corr_matrix)]);

%% 4. SVR模型训练与超参数优化
% 定义超参数搜索范围
c = [1, 100, 1000];      % 惩罚因子
g = [0.1, 1, 2];         % 核函数参数
epsilon = [0.1, 0.5, 1]; % 不敏感阈值

% 网格搜索优化
best_rmse_svr = Inf;
best_model_svr = [];
for ci = 1:length(c)
    for gi = 1:length(g)
        for ei = 1:length(epsilon)
            model = fitrsvm(X_train, y_train, ...
                'KernelFunction','rbf', ...
                'BoxConstraint', c(ci), ...
                'KernelScale', 1/sqrt(g(gi)), ... 
                'Epsilon', epsilon(ei));
            
            % 交叉验证
            cv_model = crossval(model, 'KFold', 10);
            cv_rmse = sqrt(kfoldLoss(cv_model));
            
            if cv_rmse < best_rmse_svr
                best_rmse_svr = cv_rmse;
                best_model_svr = model;
                best_params_svr = struct('c', c(ci), 'g', g(gi), 'epsilon', epsilon(ei));
            end
        end
    end
end
disp(['SVR最佳超参数: c=', num2str(best_params_svr.c), ', g=', num2str(best_params_svr.g), ...
      ', ε=', num2str(best_params_svr.epsilon)]);
disp(['SVR最佳交叉验证RMSE: ', num2str(best_rmse_svr)]);

%% 5. 随机森林模型训练与超参数优化
% 定义超参数搜索范围
num_trees = [50, 100, 200];       % 树的数量
min_leaf_size = [1, 2, 5];        % 叶子节点最小样本数

% 网格搜索优化
best_rmse_rf = Inf;
best_model_rf = [];
for nt = 1:length(num_trees)
    for ml = 1:length(min_leaf_size)
        % 创建随机森林模型
        model = TreeBagger(num_trees(nt), X_train, y_train, ...
            'Method', 'regression', ...
            'OOBPrediction', 'on', ...
            'MinLeafSize', min_leaf_size(ml), ...
            'Options', statset('UseParallel', false));
        
        % 使用袋外误差评估模型
        oob_pred = oobPredict(model);
        oob_rmse = sqrt(mean((y_train - oob_pred).^2));
        
        if oob_rmse < best_rmse_rf
            best_rmse_rf = oob_rmse;
            best_model_rf = model;
            best_params_rf = struct('num_trees', num_trees(nt), ...
                                    'min_leaf_size', min_leaf_size(ml));
        end
    end
end
disp(['随机森林最佳超参数: 树数量=', num2str(best_params_rf.num_trees), ...
      ', 最小叶子样本数=', num2str(best_params_rf.min_leaf_size)]);
disp(['随机森林最佳OOB RMSE: ', num2str(best_rmse_rf)]);

%% 6. 模型融合（简单平均）
% 计算测试集预测值
y_pred_svr = predict(best_model_svr, X_test);
y_pred_rf = predict(best_model_rf, X_test);

% 简单平均融合
y_pred_ensemble = (y_pred_svr + y_pred_rf) / 2;

%% 7. 完整约束条件处理（罚函数法）
% 计算约束违反程度
violations = zeros(size(X_test,1), 1);
for i = 1:size(X_test,1)
    % 反归一化获取实际物理值
    WOB = X_test(i,2)*sigma(2) + mu(2); % 钻压(ton)
    RPM = X_test(i,3)*sigma(3) + mu(3);  % 转速(r/min)
    Q = X_test(i,5)*sigma(5) + mu(5);    % 泵量(L/s)
    ROP = y_pred_ensemble(i);            % 预测钻速(m/h)
    
    % 检查基本约束
    if WOB < WOB_min || WOB > WOB_max
        violations(i) = violations(i) + 1;
    end
    if RPM < RPM_min || RPM > RPM_max
        violations(i) = violations(i) + 1;
    end
    if Q < Q_min || Q > Q_max
        violations(i) = violations(i) + 1;
    end
    if ROP < ROP_min || ROP > ROP_max
        violations(i) = violations(i) + 1;
    end
    if WOB * RPM >= K
        violations(i) = violations(i) + 1;
    end
    if (WOB == WOB_max) && (RPM == RPM_max)
        violations(i) = violations(i) + 1;
    end
    
    % 计算钻头寿命约束
    Tf = ((C1/2 + 1) - (C1/2 * h^2 + h)) * (D2 - D1*WOB) / ...
         (Af * (a1*RPM + a2*RPM^2));
    if Tf < T
        violations(i) = violations(i) + 1;
    end
end
disp(['测试集中违反约束的样本比例: ', num2str(mean(violations>0)*100), '%']);

%% 8. 结果可视化与评估
% 计算各模型RMSE
rmse_svr = sqrt(mean((y_pred_svr - y_test).^2));
rmse_rf = sqrt(mean((y_pred_rf - y_test).^2));
rmse_ensemble = sqrt(mean((y_pred_ensemble - y_test).^2));

fprintf('\n模型评估结果:\n');
fprintf('----------------------------------------\n');
fprintf('SVR测试集RMSE:\t\t%.4f\n', rmse_svr);
fprintf('随机森林测试集RMSE:\t%.4f\n', rmse_rf);
fprintf('融合模型测试集RMSE:\t%.4f\n', rmse_ensemble);
fprintf('----------------------------------------\n');

% 绘制预测对比图
figure;
plot(y_test, 'b-o', 'LineWidth', 2, 'MarkerSize', 8);
hold on;
plot(y_pred_svr, 'r--s', 'LineWidth', 1.5, 'MarkerSize', 8);
plot(y_pred_rf, 'g--d', 'LineWidth', 1.5, 'MarkerSize', 8);
plot(y_pred_ensemble, 'm--^', 'LineWidth', 1.5, 'MarkerSize', 8);
xlabel('测试样本编号');
ylabel('钻速ROP (m/h)');
title('钻速ROP预测结果对比');
legend('实际值', 'SVR预测', '随机森林预测', '融合模型预测', 'Location', 'best');
grid on;

% 绘制残差图
figure;
residuals_svr = y_test - y_pred_svr;
residuals_rf = y_test - y_pred_rf;
residuals_ensemble = y_test - y_pred_ensemble;

subplot(3,1,1);
plot(residuals_svr, 'r-*', 'LineWidth', 1.5);
hold on;
plot(xlim, [0 0], 'k--');
title('SVR预测残差');
ylabel('残差(m/h)');
grid on;

subplot(3,1,2);
plot(residuals_rf, 'g-*', 'LineWidth', 1.5);
hold on;
plot(xlim, [0 0], 'k--');
title('随机森林预测残差');
ylabel('残差(m/h)');
grid on;

subplot(3,1,3);
plot(residuals_ensemble, 'm-*', 'LineWidth', 1.5);
hold on;
plot(xlim, [0 0], 'k--');
title('融合模型预测残差');
xlabel('测试样本编号');
ylabel('残差(m/h)');
grid on;

%% 9. 特征重要性分析（基于相关性和预测能力）
fprintf('\n计算特征重要性...\n');

% 方法1：基于特征与目标变量的相关性
corr_importance = abs(corr(X_train, y_train));

% 方法2：基于特征删除的影响（计算每个特征的重要性）
num_features = size(X_train, 2);
drop_importance = zeros(num_features, 1);

% 创建一个基础模型用于比较
base_model = TreeBagger(best_params_rf.num_trees, X_train, y_train, ...
    'Method', 'regression', ...
    'MinLeafSize', best_params_rf.min_leaf_size, ...
    'Options', statset('UseParallel', false));

% 计算基础模型的性能
base_pred = predict(base_model, X_test);
base_rmse = sqrt(mean((y_test - base_pred).^2));

% 逐个删除特征并评估性能下降
for i = 1:num_features
    % 删除当前特征
    X_train_reduced = [X_train(:, 1:i-1), X_train(:, i+1:end)];
    X_test_reduced = [X_test(:, 1:i-1), X_test(:, i+1:end)];
    
    % 训练模型
    reduced_model = TreeBagger(best_params_rf.num_trees, X_train_reduced, y_train, ...
        'Method', 'regression', ...
        'MinLeafSize', best_params_rf.min_leaf_size, ...
        'Options', statset('UseParallel', false));
    
    % 评估模型性能
    reduced_pred = predict(reduced_model, X_test_reduced);
    reduced_rmse = sqrt(mean((y_test - reduced_pred).^2));
    
    % 计算性能下降作为特征重要性
    drop_importance(i) = reduced_rmse - base_rmse;
end

% 归一化两种重要性评分
corr_importance = corr_importance / sum(corr_importance);
drop_importance = drop_importance / sum(drop_importance);

% 综合两种方法的重要性
feature_importance = (corr_importance + drop_importance) / 2;

% 绘制特征重要性图
figure;
bar(feature_importance);
set(gca, 'XTick', 1:num_features, 'XTickLabel', {'井深(m)', '钻压WOB(ton)', '转速RPM(r/min)', '扭矩(kN·m)', '泵量Q(L/s)', '立压(MPa)'});
title('特征重要性分析');
xlabel('特征');
ylabel('重要性');
grid on;

%% 10. 去噪前后对比图
feature_names = {'井深(m)', '钻压WOB(ton)', '转速RPM(r/min)', '扭矩(kN·m)', '泵量Q(L/s)', '立压(MPa)'};
figure('Position', [100, 100, 1200, 800]);

for i = 1:6
    subplot(3, 2, i);
    
    % 绘制原始数据
    plot(X_train_raw(:, i), 'b-', 'LineWidth', 1.5);
    hold on;
    
    % 绘制去噪后数据（注意要反归一化）
    plot(X_train(:, i) * sigma(i) + mu(i), 'r--', 'LineWidth', 1.5);
    
    title([feature_names{i}, ' 去噪前后对比']);
    xlabel('样本编号');
    ylabel(feature_names{i});
    legend('原始数据', '去噪后数据', 'Location', 'best');
    grid on;
end

sgtitle(['各特征去噪前后对比 (阈值系数: ', num2str(threshold_factor), ')'], 'FontSize', 16);