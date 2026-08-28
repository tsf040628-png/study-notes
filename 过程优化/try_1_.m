%% 预测模型PSO参数优化系统
clc; clear; close all;

%% 1. 加载已训练模型和数据
load('svr_model.mat'); % 加载训练好的SVR模型
dataFile = 'data.xlsx'; 
dataTable = readtable(dataFile, 'Sheet', 'Sheet2');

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
%% 2. 定义约束参数
constraints = struct(...
    'var_lb', [-4.5, -5.5, -3.5, -4.0, -5.0], ...  % X下限
    'var_ub', [2.5, 2.5, 3.0, 2.5, 3.0], ...       % X上限
    'Y_range', [-3.5, 3.0], ...                   % Y范围
    'min_corr', struct('X3Y',0.5, 'X1X2',0.8), ... % 相关系数
    'energy_balance', @(X,Y) (0.8*X(:,2) + 0.5*X(:,4) - 1.7) - Y); % 能量约束

%% 3. 粒子群优化(PSO)参数设置
n_particles = 50;     % 粒子数量
max_iter = 100;       % 最大迭代次数
w = 0.729;            % 惯性权重
c1 = 1.49445;         % 个体学习因子
c2 = 1.49445;         % 群体学习因子

% 优化变量范围 [X1, X2, X3, X4, X5]
lb = constraints.var_lb;
ub = constraints.var_ub;
n_vars = length(lb);  % 优化变量个数

%% 4. 对测试集每个样本进行PSO优化
n_test = size(X_test, 2);
optimized_X = zeros(size(X_test));
optimized_Y = zeros(size(y_test));

for i = 1:n_test
    % 执行PSO优化
    [best_X, best_Y] = pso_optimization(best_model, X_test(:,i), lb, ub, n_particles, max_iter, w, c1, c2);
    
    % 存储结果
    optimized_X(:, i) = best_X;
    optimized_Y(i) = best_Y;
end

%% 5. 结果对比
% 原始Y值
original_Y = y_test;

% 优化后的Y值
optimized_Y = optimized_Y';

% 对比
fprintf('原始Y值: \n');
disp(original_Y);
fprintf('优化后的Y值: \n');
disp(optimized_Y);

% 计算提升
improvement = optimized_Y - original_Y;
fprintf('提升: \n');
disp(improvement);

%% 6. 结果分析与可视化
figure('Position', [100,100,1200,800]);

% 预测结果对比
subplot(2,2,1);
plot(y_test, 'k-o', 'LineWidth', 1.5, 'DisplayName', '实际值'); hold on;
plot(original_Y, 'b--s', 'LineWidth', 1.5, 'DisplayName', '原始预测');
plot(optimized_Y, 'r--^', 'LineWidth', 1.5, 'DisplayName', '优化预测');
xlabel('测试样本'); ylabel('蒸汽量');
title('预测结果对比');
legend('show'); grid on;

% X3优化前后对比（以X3为例）
subplot(2,2,2);
plot(X_test(:,3), 'b-o', 'LineWidth', 1.5, 'DisplayName', '原始X3'); hold on;
plot(optimized_X(:,3), 'r-s', 'LineWidth', 1.5, 'DisplayName', '优化X3');
xlabel('测试样本'); ylabel('X3值');
title('X3参数优化');
legend('show'); grid on;

% 改进量分析
subplot(2,2,3);
bar(improvement);
xlabel('测试样本'); ylabel('Y改进量');
title('优化改进量');
grid on;

%% 7. 定义PSO优化函数
function [best_params, best_rop] = pso_optimization(model, fixed_params, lb, ub, n_particles, max_iter, w, c1, c2)
    n_vars = length(lb);
    
    % 初始化粒子群
    particles = repmat(lb, n_particles, 1) + rand(n_particles, n_vars) .* repmat(ub-lb, n_particles, 1);
    velocities = zeros(n_particles, n_vars);
    
    % 初始化个体最优
    personal_best = particles;
    personal_best_fitness = -inf(n_particles, 1); % 初始为负无穷(因为要最大化Y)
    
    % 计算初始适应度
    for i = 1:n_particles
        [~, rop] = evaluate_particle(particles(i,:), model, fixed_params);
        personal_best_fitness(i) = rop;
    end
    
    % 初始化全局最优
    [global_best_fitness, idx] = max(personal_best_fitness);
    global_best = particles(idx, :);
    
    % PSO主循环
    for iter = 1:max_iter
        for i = 1:n_particles
            % 更新速度
            r1 = rand(1, n_vars);
            r2 = rand(1, n_vars);
            
            velocities(i,:) = w * velocities(i,:) + ...
                c1 * r1 .* (personal_best(i,:) - particles(i,:)) + ...
                c2 * r2 .* (global_best - particles(i,:));
            
            % 更新位置
            particles(i,:) = particles(i,:) + velocities(i,:);
            
            % 边界处理
            particles(i,:) = max(particles(i,:), lb);
            particles(i,:) = min(particles(i,:), ub);
            
            % 评估当前粒子
            [fitness, rop] = evaluate_particle(particles(i,:), model, fixed_params);
            
            % 更新个体最优
            if fitness > personal_best_fitness(i)
                personal_best(i,:) = particles(i,:);
                personal_best_fitness(i) = fitness;
            end
        end
        
        % 更新全局最优
        [current_max, idx] = max(personal_best_fitness);
        if current_max > global_best_fitness
            global_best_fitness = current_max;
            global_best = personal_best(idx, :);
        end
        
        % 显示迭代信息
        % if mod(iter, 10) == 0
        %     fprintf('迭代 %d: 当前最佳Y = %.4f\n', iter, global_best_fitness);
        % end
    end
    
    best_params = global_best;
    best_rop = global_best_fitness;
end

%% 8. 粒子评估函数（含约束处理）
function [fitness, rop] = evaluate_particle(x, model, fixed_params)
    global constraints
    
    % 构建完整输入向量
    input = [fixed_params(1), x(1), fixed_params(2), x(2), fixed_params(3), x(3)]'; % 假设固定参数和优化参数组合
    
    % 预测
    y_pred = predict(model, input);
    
    % 约束违反惩罚项
    penalty = 0;
    
    % 1. 变量范围检查
    if any(x < constraints.var_lb) || any(x > constraints.var_ub)
        penalty = penalty + 1e6;
    end
    
    % 2. Y范围检查
    if y_pred < constraints.Y_range(1) || y_pred > constraints.Y_range(2)
        penalty = penalty + 1e6;
    end
    
    % 3. 相关系数检查（X3-Y）
    corr_X3Y = corr(input(:,3), y_pred);
    if corr_X3Y < constraints.min_corr.X3Y
        penalty = penalty + 1e6 * (constraints.min_corr.X3Y - corr_X3Y);
    end
    
    % 4. 相关系数检查（X1-X2）
    corr_X1X2 = corr(input(:,1), input(:,2));
    if corr_X1X2 < constraints.min_corr.X1X2
        penalty = penalty + 1e6 * (constraints.min_corr.X1X2 - corr_X1X2);
    end
    
    % 5. 能量平衡约束
    energy_violation = constraints.energy_balance(input, y_pred) > 0;
    if any(energy_violation)
        penalty = penalty + 1e5 * sum(energy_violation);
    end
    
    % 适应度 = Y - 惩罚项
    fitness = y_pred - penalty;
end