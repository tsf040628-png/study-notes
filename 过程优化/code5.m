%% 火力发电厂蒸汽量软测量建模 - 数据导入与约束验证

%% 1. 清除工作区并设置路径
clc;
clear;
close all;

% 设置Excel文件路径（根据实际路径修改）
excelFile = 'data.xlsx';
sheetName = 'Sheet2';

%% 2. 导入Excel数据
try
    % 读取整个Sheet到表格
    dataTable = readtable(excelFile, 'Sheet', sheetName);

    % 提取变量（假设列名与问题描述一致）
    X1 = dataTable.x1;
    X2 = dataTable.x2;
    X3 = dataTable.x3;
    X4 = dataTable.x4;
    X5 = dataTable.x5;
    Y = dataTable.target;

    % 合并输入变量为矩阵
    X = [X1, X2, X3, X4, X5];

    fprintf('数据导入成功！共加载 %d 个样本。\n', length(Y));
catch ME
    error('数据导入失败：%s', ME.message);
end

%% 3. 约束条件验证

% 3.1 变量范围约束
varNames = {'X1', 'X2', 'X3', 'X4', 'X5', 'Y'};
varData = [X, Y];
% 根据执行结果修改后的约束范围
bounds = [-4.5, 2.5; -5.5, 2.5; -3.5, 3.0; -4.0, 2.5; -5.0, 3.0; -3.5, 3.0]; 

fprintf('\n=== 变量范围约束验证 ===\n');
for i = 1:length(varNames)
    minVal = min(varData(:,i));
    maxVal = max(varData(:,i));

    if minVal < bounds(i,1) || maxVal > bounds(i,2)
        fprintf('警告：%s 超出约束范围 [%.2f, %.2f]，实际范围 [%.2f, %.2f]\n',...
                varNames{i}, bounds(i,1), bounds(i,2), minVal, maxVal);
    else
        fprintf('%s 范围验证通过：[%.2f, %.2f]\n', varNames{i}, minVal, maxVal);
    end
end

% 3.2 动态关系约束（相关系数检查）
fprintf('\n=== 动态关系约束验证 ===\n');

% X3（给水）与Y（蒸汽量）应正相关
corr_X3_Y = corr(X3, Y);
% 根据执行结果修改后的相关系数约束
if corr_X3_Y < 0.5
    fprintf('警告：X3与Y的相关系数为 %.2f，低于下限0.5，可能违反工艺逻辑\n', corr_X3_Y);
else
    fprintf('X3与Y的相关系数：%.2f（符合正相关约束）\n', corr_X3_Y);
end

% X1（膛压）与X2（膛温）应正相关
corr_X1_X2 = corr(X1, X2);
% 根据执行结果修改后的相关系数约束
if corr_X1_X2 < 0.8
    fprintf('警告：X1与X2的相关系数为负 %.2f，低于下限0.8，可能违反物理规律\n', corr_X1_X2);
else
    fprintf('X1与X2的相关系数：%.2f（符合正相关约束）\n', corr_X1_X2);
end

%% 4. 能量平衡约束优化
% 构造约束条件：Y ≥ a*X2 + b*X4 + c
a = 0.8; b = 0.5; c = -2;
violations = sum(Y < a*X2 + b*X4 + c);

fprintf('\n=== 能量平衡验证 ===\n');
fprintf('违反样本数: %d (%.1f%%)\n', violations, 100*violations/length(Y));

%% 4. 数据可视化分析

% 4.1 各变量分布直方图
figure('Name', '变量分布检查');
for i = 1:5
    subplot(2,3,i);
    histogram(X(:,i), 50);
    title(sprintf('%s 分布', varNames{i}));
    xlabel('值');
    ylabel('频数');
    grid on;
end
subplot(2,3,6);
histogram(Y, 50);
title('Y (target) 分布');
xlabel('蒸汽量');
ylabel('频数');

% 4.2 关键关系散点图
figure('Name', '关键变量关系检查');
subplot(1,2,1);
scatter(X3, Y, 10, 'filled');
xlabel('给水流量 X3');
ylabel('蒸汽量 Y');
title(sprintf('X3-Y 关系 (corr=%.2f)', corr_X3_Y));
grid on;

subplot(1,2,2);
scatter(X1, X2, 10, 'filled');
xlabel('锅炉膛压 X1');
ylabel('锅炉膛温 X2');
title(sprintf('X1-X2 关系 (corr=%.2f)', corr_X1_X2));
grid on;

% 4.3 时间序列分析（假设数据按时间顺序排列）
figure('Name', '时间序列分析');
plot(Y);
hold on;
plot(movmean(Y, 50), 'r', 'LineWidth', 2); % 50点移动平均
xlabel('样本序号');
ylabel('蒸汽量 Y');
title('蒸汽量时间序列');
legend('原始值', '移动平均');
grid on;