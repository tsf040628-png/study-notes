% 工业过程故障诊断系统（小波去噪+Z-score归一化版）
clear; clc; close all;

%% 1. 数据加载部分
load("simout.mat");        % 正常工况数据
load("simout_err1.mat");   % 故障类型1数据
load("simout_err2.mat");   % 故障类型2数据
load("simout_err3.mat");   % 故障类型3数据
load("simout_err4.mat");   % 故障类型4数据
load("simout_err5.mat");   % 故障类型5数据

%% 2. 数据预处理（小波去噪 + Z-score归一化）
% 小波去噪处理所有数据
simout_denoised = wdenoise(simout);
simout_err1_denoised = wdenoise(simout_err1);
simout_err2_denoised = wdenoise(simout_err2);
simout_err3_denoised = wdenoise(simout_err3);
simout_err4_denoised = wdenoise(simout_err4);
simout_err5_denoised = wdenoise(simout_err5);

% 合并所有数据进行Z-score归一化（保持全局一致性）
all_data = [simout_denoised; simout_err1_denoised; simout_err2_denoised; ...
            simout_err3_denoised; simout_err4_denoised; simout_err5_denoised];
all_data_z = zscore(all_data);

% 分割回各数据集
n_samples = size(simout,1);
simout_z = all_data_z(1:n_samples,:);
simout_err1_z = all_data_z(n_samples+1:2*n_samples,:);
simout_err2_z = all_data_z(2*n_samples+1:3*n_samples,:);
simout_err3_z = all_data_z(3*n_samples+1:4*n_samples,:);
simout_err4_z = all_data_z(4*n_samples+1:5*n_samples,:);
simout_err5_z = all_data_z(5*n_samples+1:6*n_samples,:);

%% 3. 数据准备和划分
% 为每种数据添加标签
simout_lab1 = [simout_err1_z, ones(n_samples,1)];  % 故障类型1
simout_lab2 = [simout_err2_z, 2*ones(n_samples,1)];  % 故障类型2
simout_lab3 = [simout_err3_z, 3*ones(n_samples,1)];  % 故障类型3
simout_lab4 = [simout_err4_z, 4*ones(n_samples,1)];  % 故障类型4
simout_lab5 = [simout_err5_z, 5*ones(n_samples,1)];  % 故障类型5
simout_lab6 = [simout_z, 6*ones(n_samples,1)];  % 正常工况

% 设置随机种子
rng(1);

% 数据划分（70%训练，30%测试）
[trainIdx1, testIdx1] = splitData(n_samples, 0.7);
[trainIdx2, testIdx2] = splitData(n_samples, 0.7);
[trainIdx3, testIdx3] = splitData(n_samples, 0.7);
[trainIdx4, testIdx4] = splitData(n_samples, 0.7);
[trainIdx5, testIdx5] = splitData(n_samples, 0.7);
[trainIdx6, testIdx6] = splitData(n_samples, 0.7);

% 合并数据
trainData = [simout_lab1(trainIdx1,:); simout_lab2(trainIdx2,:); ...
             simout_lab3(trainIdx3,:); simout_lab4(trainIdx4,:); ...
             simout_lab5(trainIdx5,:); simout_lab6(trainIdx6,:)];

testData = [simout_lab1(testIdx1,:); simout_lab2(testIdx2,:); ...
            simout_lab3(testIdx3,:); simout_lab4(testIdx4,:); ...
            simout_lab5(testIdx5,:); simout_lab6(testIdx6,:)];

% 打乱数据顺序
trainData = trainData(randperm(size(trainData,1)),:);
testData = testData(randperm(size(testData,1)),:);

% 分离特征和标签
X_train = trainData(:,1:41);
Y_train = trainData(:,42);
X_test = testData(:,1:41);
Y_test = testData(:,42);

%% 4. 分类器训练和评估
classifiers = {
    {'SVM', @trainOptimizedSVMClassifier}, ...
    {'随机森林', @trainRandomForestClassifier}, ...
    {'KNN', @trainKNNClassifier}, ...
    {'梯度提升树', @trainGradientBoostingClassifier}
};

% 创建一个大图显示所有分类器结果
figure('Name', '分类器性能评估（小波去噪+Z-score）', 'Position', centerFigurePosition(1000, 700));

for i = 1:length(classifiers)
    name = classifiers{i}{1};
    trainFunc = classifiers{i}{2};
    
    fprintf('===== %s分类 =====\n', name);
    [model, acc, cm, scores] = trainFunc(X_train, Y_train, X_test, Y_test);
    
    % 绘制混淆矩阵
    subplot(2, length(classifiers), i);
    plotConfusionMatrix(cm, {'故障1','故障2','故障3','故障4','故障5','正常'}, ...
                       [name ' 混淆矩阵 (准确率: ' num2str(round(acc*100,1)) '%)']);
    
    % 绘制简化ROC曲线（故障 vs 正常）
    subplot(2, length(classifiers), i + length(classifiers));
    plotBinaryROC(Y_test, scores, name);
end

% 显示所有分类器准确率比较
figure('Name', '分类器性能比较（小波去噪+Z-score）', 'Position', centerFigurePosition(800, 400));
acc_values = zeros(1, length(classifiers));
for i = 1:length(classifiers)
    % 重新计算准确率以确保正确性
    [~, acc_values(i)] = classifiers{i}{2}(X_train, Y_train, X_test, Y_test);
end
bar(acc_values);
set(gca, 'XTickLabel', {'SVM', '随机森林', 'KNN', '梯度提升树'});
ylabel('准确率');
title('不同分类器性能比较（小波去噪+Z-score）');
ylim([0 1.1]);
grid on;

% 在柱状图上显示准确率数值
text(1:length(classifiers), acc_values, ...
    num2str(acc_values', '%.3f'),...
    'vert', 'bottom', 'horiz', 'center', 'FontWeight', 'bold');

%% 辅助函数定义
function [trainIdx, testIdx] = splitData(n, trainRatio)
    r = randperm(n);
    trainIdx = r(1:floor(n*trainRatio));
    testIdx = r(floor(n*trainRatio)+1:end);
end

function [model, acc, cm, scores] = trainOptimizedSVMClassifier(X_train, Y_train, X_test, Y_test)
    t = templateSVM('Standardize', false, 'KernelFunction', 'rbf', ... % 注意这里Standardize设为false，因为已经Z-score归一化
                   'KernelScale', 'auto', 'BoxConstraint', 1);
    model = fitcecoc(X_train, Y_train, 'Learners', t, 'Coding', 'onevsall');
    
    [~, scores] = predict(model, X_test);
    Y_pred = predict(model, X_test);
    acc = sum(Y_pred == Y_test) / length(Y_test);
    cm = confusionmat(Y_test, Y_pred);
    fprintf('优化SVM准确率: %.2f%%\n', acc*100);
end

function [model, acc, cm, scores] = trainRandomForestClassifier(X_train, Y_train, X_test, Y_test)
    model = TreeBagger(150, X_train, Y_train, 'Method', 'classification', ...
                      'OOBPrediction', 'on', 'MinLeafSize', 3);
    
    [Y_pred_str, scores] = predict(model, X_test);
    Y_pred = str2double(Y_pred_str);
    
    if iscell(scores)
        scores = cell2mat(cellfun(@str2double, scores, 'UniformOutput', false));
    end
    
    acc = sum(Y_pred == Y_test) / length(Y_test);
    cm = confusionmat(Y_test, Y_pred);
    fprintf('随机森林准确率: %.2f%%\n', acc*100);
end

function [model, acc, cm, scores] = trainKNNClassifier(X_train, Y_train, X_test, Y_test)
    model = fitcknn(X_train, Y_train, 'NumNeighbors', 5, ...
                   'Distance', 'euclidean', 'Standardize', false); % 已归一化，不再标准化
    
    [~, scores] = predict(model, X_test);
    Y_pred = predict(model, X_test);
    acc = sum(Y_pred == Y_test) / length(Y_test);
    cm = confusionmat(Y_test, Y_pred);
    fprintf('KNN准确率: %.2f%%\n', acc*100);
end

function [model, acc, cm, scores] = trainGradientBoostingClassifier(X_train, Y_train, X_test, Y_test)
    t = templateTree('MaxNumSplits', 100, 'MinLeafSize', 5);
    model = fitcensemble(X_train, Y_train, ...
                        'Method', 'AdaBoostM2', ...
                        'NumLearningCycles', 200, ...
                        'Learners', t, ...
                        'LearnRate', 0.1);
    
    [~, scores] = predict(model, X_test);
    Y_pred = predict(model, X_test);
    acc = sum(Y_pred == Y_test) / length(Y_test);
    cm = confusionmat(Y_test, Y_pred);
    fprintf('梯度提升树准确率: %.2f%%\n', acc*100);
end

function plotConfusionMatrix(cm, labels, titleStr)
    imagesc(cm);
    colormap(jet);
    colorbar;
    xticks(1:length(labels));
    yticks(1:length(labels));
    xticklabels(labels);
    yticklabels(labels);
    xlabel('预测类别');
    ylabel('真实类别');
    title(titleStr);
    
    [rows, cols] = size(cm);
    for i = 1:rows
        for j = 1:cols
            text(j, i, num2str(cm(i,j)),...
                'HorizontalAlignment', 'center',...
                'Color', 'white');
        end
    end
end

function plotBinaryROC(Y_test, scores, modelName)
    binary_labels = Y_test < 6;
    
    if size(scores, 2) > 1
        binary_scores = max(scores(:,1:5), [], 2);
    else
        binary_scores = scores(:);
    end
    
    [X,Y,~,AUC] = perfcurve(binary_labels, binary_scores, 1);
    
    plot(X, Y, 'b-', 'LineWidth', 2);
    hold on;
    plot([0 1], [0 1], 'k--');
    xlabel('假阳性率 (FPR)');
    ylabel('真阳性率 (TPR)');
    title(sprintf('%s\nROC曲线 (AUC = %.3f)', modelName, AUC));
    legend(['当前分类器 (AUC = ' num2str(round(AUC,3))], '随机猜测', 'Location', 'southeast');
    grid on;
    hold off;
    
    [~, idx] = max(Y - X);
    hold on;
    plot(X(idx), Y(idx), 'ro', 'MarkerSize', 8, 'LineWidth', 1.5);
    text(X(idx)+0.05, Y(idx)-0.05, sprintf('最佳点\n(%.2f, %.2f)', X(idx), Y(idx)), ...
        'Color', 'r', 'FontSize', 9);
    hold off;
    
    xlim([0 1]);
    ylim([0 1]);
end

function pos = centerFigurePosition(width, height)
    screenSize = get(0, 'ScreenSize');
    x = (screenSize(3) - width)/2;
    y = (screenSize(4) - height)/2;
    pos = [x y width height];
end