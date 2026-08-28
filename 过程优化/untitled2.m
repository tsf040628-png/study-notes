%% ===================== 预测模型参数优化系统(PSO优化) =====================
clc; clear; close all;

%% 1. 加载预训练模型和数据
model_file = 'svr_model.mat';
data_file = 'data.xlsx'; 
sheet_name = 'Sheet2';

% 加载模型和约束
load(model_file, 'best_model', 'mu_x', 'sigma_x', 'mu_y', 'sigma_y', 'constraints');

raw_data = readtable(data_file, 'Sheet', sheet_name);

X_all = raw_data{:,1:5};
Y_all = raw_data.target;

% 复现原始数据分割
rng(42);
n = size(X_all,1);
train_idx = randperm(n, round(0.8*n));
test_idx = setdiff(1:n, train_idx);
X_test = X_all(test_idx,:);
y_test = Y_all(test_idx);

%% 2. 优化参数配置
optim_params = {
    % 参数名  是否优化  下限    上限    初始值
    'X1',    false,   -4.5,   2.5,    X_test(:,1);
    'X2',    false,   -5.5,   2.5,    X_test(:,2);
    'X3',    true,    -3.5,   3.0,    X_test(:,3); % 主优化参数
    'X4',    false,   -4.0,   2.5,    X_test(:,4);
    'X5',    false,   -5.0,   3.0,    X_test(:,5)
};

% 提取优化参数信息
optim_mask = cell2mat(optim_params(:,2));
param_lb = cell2mat(optim_params(optim_mask,3));
param_ub = cell2mat(optim_params(optim_mask,4));

%% 3. 执行优化流程
n_samples = size(X_test,1);
results = struct('X_original', X_test, 'X_optimized', zeros(size(X_test)), ...
                'Y_original', zeros(n_samples,1), 'Y_optimized', zeros(n_samples,1));

% PSO参数
n_particles = 50;
max_iter = 100;

for i = 1:n_samples
    % 固定非优化参数
    fixed_params = X_test(i, ~optim_mask);
    
    % 执行PSO优化
    [x_optim, y_optim] = pso_optimize(best_model, fixed_params, optim_mask, ...
                        mu_x, sigma_x, mu_y, sigma_y, constraints, ...
                        param_lb, param_ub, n_particles, max_iter);
    
    % 重构完整参数
    x_full = X_test(i,:);
    x_full(optim_mask) = x_optim;
    
    % 存储结果
    results.X_optimized(i,:) = x_full;
    results.Y_original(i) = predict_with_model(best_model, X_test(i,:), mu_x, sigma_x, mu_y, sigma_y);
    results.Y_optimized(i) = y_optim;
    
    % 显示进度
    fprintf('样本%d: 原始Y=%.4f → 优化Y=%.4f\n', i, results.Y_original(i), y_optim);
end

%% ===================== 优化后的可视化布局 =====================
figure('Position', [100, 100, 1000, 900], 'Color', 'w');

% 1. 预测结果对比（顶部主图）
subplot(3,2,[1 2]);
hold on;
grid on;
h1 = plot(y_test, 'ko-', 'LineWidth', 1.8, 'MarkerSize', 8, 'MarkerFaceColor', 'k');
h2 = plot(results.Y_original, 'bs--', 'LineWidth', 1.5, 'MarkerSize', 8);
h3 = plot(results.Y_optimized, 'r^:', 'LineWidth', 1.5, 'MarkerSize', 8);
xlabel('测试样本序号', 'FontSize', 11, 'FontWeight', 'bold');
ylabel('目标值 Y', 'FontSize', 11, 'FontWeight', 'bold');
title('预测结果对比', 'FontSize', 12, 'FontWeight', 'bold');
legend([h1 h2 h3], {'实际值','原始预测','优化预测'}, ...
       'Location', 'northoutside', 'Orientation', 'horizontal');
set(gca, 'FontSize', 10, 'GridAlpha', 0.3, 'Box', 'on');
xlim([0 length(y_test)+1]);

% 2. X3参数优化对比（左中）
subplot(3,2,3);
hold on;
grid on;
area(results.X_original(:,3), 'FaceColor', [0 0.5 1], 'FaceAlpha', 0.3, 'EdgeColor', 'none');
area(results.X_optimized(:,3), 'FaceColor', [1 0.3 0.3], 'FaceAlpha', 0.3, 'EdgeColor', 'none');
plot(results.X_original(:,3), 'b-', 'LineWidth', 2);
plot(results.X_optimized(:,3), 'r--', 'LineWidth', 2);
xlabel('测试样本序号', 'FontSize', 11, 'FontWeight', 'bold');
ylabel('X3 参数值', 'FontSize', 11, 'FontWeight', 'bold');
title('X3参数优化对比', 'FontSize', 12, 'FontWeight', 'bold');
legend({'原始范围','优化范围','原始值','优化值'}, 'Location', 'best');
set(gca, 'FontSize', 10, 'GridAlpha', 0.3, 'Box', 'on');
xlim([0 length(y_test)+1]);

% 3. 改进量分析（右中）
subplot(3,2,4);
improvement = results.Y_optimized - results.Y_original;
hold on;
grid on;
bar(improvement, 'FaceColor', [0.3 0.6 0.9], 'EdgeColor', 'none');
hline = yline(mean(improvement), '--', sprintf('平均提升: %.1f%%', 100*mean(improvement./abs(results.Y_original))), ...
              'LineWidth', 2, 'Color', 'r', 'LabelVerticalAlignment', 'bottom');
xlabel('测试样本序号', 'FontSize', 11, 'FontWeight', 'bold');
ylabel('Y 改进量', 'FontSize', 11, 'FontWeight', 'bold');
title('优化改进量分析', 'FontSize', 12, 'FontWeight', 'bold');
set(gca, 'FontSize', 10, 'GridAlpha', 0.3, 'Box', 'on');
xlim([0 length(y_test)+1]);

% 4. 约束条件验证（底部跨列）
subplot(3,2,[5 6]);
constraint_data = [
    mean(results.X_optimized(:,3) >= constraints.var_lb(3) & results.X_optimized(:,3) <= constraints.var_ub(3));
    mean(results.Y_optimized >= constraints.Y_range(1) & results.Y_optimized <= constraints.Y_range(2));
    mean(arrayfun(@(i) constraints.energy_balance(results.X_optimized(i,:), results.Y_optimized(i)) <= 0, ...
        1:size(results.X_optimized,1)))
];

hb = bar(constraint_data*100, 'FaceColor', 'flat');
hb.CData(1,:) = [0.2 0.6 0.2];
hb.CData(2,:) = [0.4 0.8 0.4];
hb.CData(3,:) = [0.6 0.9 0.6];
hold on;
grid on;
plot(xlim, [95 95], 'r--', 'LineWidth', 1.5);
text(1:3, constraint_data*100+3, ...
    arrayfun(@(x)sprintf('%.1f%%',x), constraint_data*100, 'UniformOutput', false), ...
    'HorizontalAlignment', 'center', 'FontWeight', 'bold');
set(gca, 'XTick', 1:3, 'XTickLabel', {'X3范围约束', 'Y范围约束', '能量平衡约束'}, ...
    'YLim', [0 110], 'YTick', 0:20:100);
ylabel('满足率 (%)', 'FontSize', 11, 'FontWeight', 'bold');
title('约束条件验证 (阈值: 95%)', 'FontSize', 12, 'FontWeight', 'bold');
set(gca, 'FontSize', 10, 'GridAlpha', 0.3, 'Box', 'on');

% 添加整体标题
sgtitle('PSO参数优化系统分析报告', 'FontSize', 14, 'FontWeight', 'bold', 'Color', [0.1 0.3 0.6]);

% 保存图表
saveas(gcf, 'optimized_layout_results.png');
disp('优化布局图表已保存为 optimized_layout_results.png');


%% ===================== 5. 性能指标输出 =====================
fprintf('\n=== 系统性能报告 ===\n');
fprintf('模型类型: %s\n', class(best_model));
fprintf('测试集样本数: %d\n', length(y_test));
fprintf('原始预测RMSE: %.4f\n', sqrt(mean((y_test - results.Y_original).^2)));
fprintf('平均改进量: %.4f (%.2f%%)\n', mean(improvement), 100*mean(improvement./abs(results.Y_original)));
fprintf('最大改进量: %.4f (样本%d)\n', max(improvement), find(improvement==max(improvement),1));
fprintf('约束满足率:\n');
fprintf('  - X3范围: %d/%d (%.1f%%)\n', sum(results.X_optimized(:,3) >= constraints.var_lb(3)), ...
    length(results.X_optimized), 100*mean(results.X_optimized(:,3) >= constraints.var_lb(3)));
fprintf('  - Y范围: %d/%d (%.1f%%)\n', sum(results.Y_optimized >= constraints.Y_range(1)), ...
    length(results.Y_optimized), 100*mean(results.Y_optimized >= constraints.Y_range(1)));


%% ===================== 函数定义 =====================
function [best_params, best_y] = pso_optimize(model, fixed_params, optim_mask, ...
                            mu_x, sigma_x, mu_y, sigma_y, constraints, ...
                            lb, ub, n_particles, max_iter)
    % 参数设置
    w = 0.729;       % 惯性权重
    c1 = 1.49445;    % 个体学习因子
    c2 = 1.49445;    % 群体学习因子
    n_vars = length(lb);
    
    % 初始化粒子群
    particles = repmat(lb, n_particles,1) + rand(n_particles,n_vars).*repmat(ub-lb,n_particles,1);
    velocities = zeros(n_particles, n_vars);
    
    % 初始化最优解
    personal_best = particles;
    personal_best_fitness = -inf(n_particles,1);
    global_best_fitness = -inf;
    global_best = zeros(1,n_vars);
    
    % 计算初始适应度
    for i = 1:n_particles
        [fitness, y] = evaluate_particle(particles(i,:), model, fixed_params, ...
                            optim_mask, mu_x, sigma_x, mu_y, sigma_y, constraints);
        personal_best_fitness(i) = fitness;
        if fitness > global_best_fitness
            global_best_fitness = fitness;
            global_best = particles(i,:);
        end
    end
    
    % PSO主循环
    for iter = 1:max_iter
        for i = 1:n_particles
            % 更新速度和位置
            r1 = rand(1,n_vars);
            r2 = rand(1,n_vars);
            velocities(i,:) = w*velocities(i,:) + ...
                c1*r1.*(personal_best(i,:)-particles(i,:)) + ...
                c2*r2.*(global_best-particles(i,:));
            
            particles(i,:) = particles(i,:) + velocities(i,:);
            
            % 边界处理
            particles(i,:) = max(min(particles(i,:), ub), lb);
            
            % 评估粒子
            [fitness, y] = evaluate_particle(particles(i,:), model, fixed_params, ...
                                optim_mask, mu_x, sigma_x, mu_y, sigma_y, constraints);
            
            % 更新最优解
            if fitness > personal_best_fitness(i)
                personal_best(i,:) = particles(i,:);
                personal_best_fitness(i) = fitness;
                
                if fitness > global_best_fitness
                    global_best_fitness = fitness;
                    global_best = particles(i,:);
                end
            end
        end
    end
    
    best_params = global_best;
    best_y = global_best_fitness;
end

function [fitness, y] = evaluate_particle(x_optim, model, fixed_params, optim_mask, ...
                            mu_x, sigma_x, mu_y, sigma_y, constraints)
    % 构建完整输入向量
    x_full = zeros(size(fixed_params));
    x_full(~optim_mask) = fixed_params;
    x_full(optim_mask) = x_optim;
    
    % 标准化预测
    x_norm = (x_full - mu_x) ./ sigma_x;
    y_norm = predict(model, x_norm);
    y = y_norm * sigma_y + mu_y;
    
    % 约束违反惩罚项
    penalty = 0;
    
    % 1. 变量范围约束
    X_violation = max(0, x_full - constraints.var_ub) + max(0, constraints.var_lb - x_full);
    Y_violation = max(0, y - constraints.Y_range(2)) + max(0, constraints.Y_range(1) - y);
    
    % 2. 能量平衡约束
    energy_violation = max(0, constraints.energy_balance(x_full, y));
    
    % 总惩罚项（权重可调）
    penalty = 1000*(sum(X_violation) + Y_violation + energy_violation);
    
    % 适应度 = 预测值 - 惩罚项
    fitness = y - penalty;
end

function y = predict_with_model(model, X, mu_x, sigma_x, mu_y, sigma_y)
    X_norm = (X - mu_x) ./ sigma_x;
    y_norm = predict(model, X_norm);
    y = y_norm * sigma_y + mu_y;
end