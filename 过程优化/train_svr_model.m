clc; clear; close all;

%% ===================== 1. 数据加载与预处理 =====================
% 设置文件路径
dataFile = 'data.xlsx'; 
sheetName = 'Sheet2';
dataTable = readtable(dataFile, 'Sheet', sheetName);

% 提取变量
X = dataTable{:,1:5};  % [X1-X5]
Y = dataTable.target;

% 数据分割 (80%训练，20%测试)
rng(42); % 固定随机种子
n = size(X,1);
train_idx = randperm(n, round(0.8*n));
test_idx = setdiff(1:n, train_idx);

X_train = X(train_idx,:); y_train = Y(train_idx);
X_test = X(test_idx,:); y_test = Y(test_idx);

%% 数据标准化
[~, mu_x, sigma_x] = zscore(X_train);
[~, mu_y, sigma_y] = zscore(y_train);

X_train_norm = normalize(X_train, mu_x, sigma_x);
X_test_norm = normalize(X_test, mu_x, sigma_x);
y_train_norm = normalize(y_train, mu_y, sigma_y);

%% ===================== 2. SVR模型训练 =====================
% 超参数优化
best_model = optimize_svr(X_train_norm, y_train_norm);

%% ===================== 3. 约束条件定义 =====================
constraints = struct(...
    'var_lb', [-4.5, -5.5, -3.5, -4.0, -5.0],...  % X下限
    'var_ub', [2.5, 2.5, 3.0, 2.5, 3.0],...       % X上限
    'Y_range', [-3.5, 3.0],...                   % Y范围
    'min_corr', struct('X3Y',0.5, 'X1X2',0.8),... % 相关系数
    'energy_balance', @(X,Y) (0.8*X(:,2) + 0.5*X(:,4) - 1.7) - Y); % 能量约束

%% ===================== 4. 模型验证与约束修正 =====================
% 初始预测
[y_pred, violations] = constrained_predict(best_model, X_test,...
    mu_x, sigma_x, mu_y, sigma_y, constraints);

% 显示结果
fprintf('测试集RMSE: %.4f\n', sqrt(mean((y_test - y_pred).^2)));
print_violations(violations);

%% ===================== 5. 可视化部分 ===================== 
% 创建专业可视化面板
figure('Position', [100, 100, 1200, 800], 'Color', 'w');

% 1. 预测结果对比图
subplot(2,2,[1 2]);
hold on; grid on;
h1 = plot(y_test, 'ko-', 'LineWidth', 1.8, 'MarkerSize', 8, 'MarkerFaceColor', 'k');
h2 = plot(y_pred, 'bs--', 'LineWidth', 1.5, 'MarkerSize', 8);
xlabel('测试样本序号', 'FontSize', 11, 'FontWeight', 'bold');
ylabel('目标值 Y', 'FontSize', 11, 'FontWeight', 'bold');
title(sprintf('预测结果对比 (RMSE=%.3f)', sqrt(mean((y_test - y_pred).^2))), ...
    'FontSize', 12, 'FontWeight', 'bold');
legend([h1 h2], {'实际值','预测值'}, 'Location', 'best');
set(gca, 'FontSize', 10, 'GridAlpha', 0.3, 'Box', 'on');
xlim([0 length(y_test)+1]);

% 2. 残差分析图
subplot(2,2,3);
residuals = y_test - y_pred;
hold on; grid on;
scatter(y_pred, residuals, 80, 'filled', 'MarkerFaceColor', [0.2 0.6 0.8], ...
    'MarkerEdgeColor', 'none');
plot(xlim, [0 0], 'k-', 'LineWidth', 1.5); % 零基准线
plot(xlim, [mean(residuals) mean(residuals)], 'r--', 'LineWidth', 1.5); % 均值线
xlabel('预测值', 'FontSize', 11, 'FontWeight', 'bold');
ylabel('残差 (实际-预测)', 'FontSize', 11, 'FontWeight', 'bold');
title(sprintf('残差分析 (均值=%.2f, 标准差=%.2f)', mean(residuals), std(residuals)), ...
    'FontSize', 12, 'FontWeight', 'bold');
set(gca, 'FontSize', 10, 'GridAlpha', 0.3, 'Box', 'on');

% 3. 残差分布直方图
subplot(2,2,4);
hold on; grid on;
histogram(residuals, 15, 'FaceColor', [0.4 0.8 0.6], 'EdgeColor', 'none');
xline(mean(residuals), 'r--', 'LineWidth', 2, 'Label', sprintf('均值=%.2f', mean(residuals)));
xlabel('残差值', 'FontSize', 11, 'FontWeight', 'bold');
ylabel('频数', 'FontSize', 11, 'FontWeight', 'bold');
title('残差分布', 'FontSize', 12, 'FontWeight', 'bold');
set(gca, 'FontSize', 10, 'GridAlpha', 0.3, 'Box', 'on');

% 添加整体标题
sgtitle('模型预测性能分析报告', 'FontSize', 14, 'FontWeight', 'bold', 'Color', [0.1 0.3 0.6]);

% 保存图表
saveas(gcf, 'model_performance_analysis.png');
disp('可视化图表已保存为 model_performance_analysis.png');

%% ===================== 6. 保存模型 =====================
save('svr_model.mat', 'best_model', 'mu_x', 'sigma_x', 'mu_y', 'sigma_y',...
    'constraints', 'X_train', 'y_train');
disp('模型保存完成');

%% ================ 核心函数定义 ================
function model = optimize_svr(X, y)
    % SVR超参数优化
    c_values = [0.1, 1, 10, 100];
    epsilon_values = [0.01, 0.1, 0.5];
    gamma_values = [0.1, 1, 10];
    
    best_rmse = Inf;
    for c = c_values
        for eps = epsilon_values
            for gam = gamma_values
                mdl = fitrsvm(X, y, 'KernelFunction','rbf',...
                    'BoxConstraint',c, 'Epsilon',eps,...
                    'KernelScale',1/sqrt(gam));
                
                cv_mdl = crossval(mdl, 'KFold',5);
                cv_rmse = sqrt(kfoldLoss(cv_mdl));
                
                if cv_rmse < best_rmse
                    best_rmse = cv_rmse;
                    model = mdl;
                    params = struct('c',c, 'eps',eps, 'gam',gam);
                end
            end
        end
    end
    fprintf('最优参数: C=%.1f, ε=%.2f, γ=%.1f (CV-RMSE=%.4f)\n',...
        params.c, params.eps, params.gam, best_rmse);
end

function [y_pred, violations] = constrained_predict(model, X,...
    mu_x, sigma_x, mu_y, sigma_y, constraints)
    % 带约束的预测流程
    
    % 1. 初始预测
    X_norm = normalize(X, mu_x, sigma_x);
    y_norm = predict(model, X_norm);
    y_pred = denormalize(y_norm, mu_y, sigma_y);
    
    % 2. 约束检查
    violations = check_constraints(X, y_pred, constraints);
    
    % 3. 对违规样本进行修正
    if any(violations.mask)
        fprintf('修正%.1f%%的违规样本...\n', mean(violations.mask)*100);
        
        % 优化修正
        opt_y = optimization_correction(...
            model, X(violations.mask,:),...
            mu_x, sigma_x, mu_y, sigma_y, constraints);
        
        % 更新预测结果
        y_pred(violations.mask) = opt_y;
        
        % 重新检查约束
        violations = check_constraints(X, y_pred, constraints);
    end
end

function violations = check_constraints(X, Y, constraints)
    % 全面约束检查
    violations = struct();
    
    % 变量范围检查
    X_violation = (X < constraints.var_lb) | (X > constraints.var_ub);
    Y_violation = (Y < constraints.Y_range(1)) | (Y > constraints.Y_range(2));
    
    % 能量平衡检查
    energy_violation = constraints.energy_balance(X, Y) > 0;
    
    % 综合违规掩码
    violations.mask = any(X_violation,2) | Y_violation | energy_violation;
    
    % 详细统计
    violations.stats = struct(...
        'X_range', mean(any(X_violation,2))*100,...
        'Y_range', mean(Y_violation)*100,...
        'energy', mean(energy_violation)*100);
end

function corrected_y = optimization_correction(model, X,...
    mu_x, sigma_x, mu_y, sigma_y, constraints)
    % 基于优化的预测修正
    options = optimoptions('fmincon',...
        'Display','none',...
        'Algorithm','sqp',...
        'MaxIterations',200);
    
    n = size(X,1);
    corrected_y = zeros(n,1);
    
    parfor i = 1:n  % 并行计算加速
        % 初始猜测值
        y0 = predict(model, normalize(X(i,:), mu_x, sigma_x));
        y0 = denormalize(y0, mu_y, sigma_y);
        
        % 优化问题
        fun = @(y) (y - y0)^2;  % 目标：最小化修正幅度
        
        % 非线性约束
        nonlcon = @(y) deal(...
            constraints.energy_balance(X(i,:), y),... % 能量平衡
            []); % 无等式约束
        
        % 执行优化
        corrected_y(i) = fmincon(fun, y0,...
            [], [], [], [],... % 无线性约束
            constraints.Y_range(1), constraints.Y_range(2),... % Y范围
            nonlcon, options);
    end
end

function X_norm = normalize(X, mu, sigma)
    % 数据标准化
    X_norm = (X - mu) ./ sigma;
end

function X = denormalize(X_norm, mu, sigma)
    % 数据反标准化
    X = X_norm .* sigma + mu;
end

function print_violations(v)
    % 打印约束违反情况
    fprintf('约束违反统计:\n');
    fprintf('- 输入变量范围: %.1f%%\n', v.stats.X_range);
    fprintf('- 输出变量范围: %.1f%%\n', v.stats.Y_range);
    fprintf('- 能量平衡约束: %.1f%%\n', v.stats.energy);
    if any(v.mask)
        fprintf('※ 已对违规样本进行修正\n');
    else
        fprintf('√ 所有样本满足约束条件\n');
    end
end