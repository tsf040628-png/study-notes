clear; clc; close all;

%% 1. 数据加载
load("simout.mat");
load("simout_err1.mat");
load("simout_err2.mat");
load("simout_err3.mat");
load("simout_err4.mat");
load("simout_err5.mat");

%% 2. 数据预处理和可视化
%% 2.1 数据基本统计分析
A_Feed = simout(:,1);

figure('Name', '数据质量分析', 'Position', [100 100 1200 800]);
subplot(2,2,1);
plot(A_Feed);
title('A Feed(时序特征)');
xlabel('样本点');
ylabel('值');

subplot(2,2,2);
histogram(A_Feed, 50);
title('A Feed(直方图)');
xlabel('值');
ylabel('频数');

subplot(2,2,3);
boxplot(A_Feed, 'Labels', {'A_Feed'}, 'Whisker', 1.5);
title('A Feed(箱线图)');
ylabel('值');

subplot(2,2,4);
area(A_Feed);
title('A Feed(填充区二维绘图)');
xlabel('样本点');
ylabel('值');

%% 2.2 数据预处理 - 去噪
A_Feed_Wden = wdenoise(A_Feed);

window_sizes = [3, 30, 60];
A_Feed_Smooth = cell(length(window_sizes), 1);
for i = 1:length(window_sizes)
    A_Feed_Smooth{i} = smoothdata(A_Feed, 'movmean', window_sizes(i));
end

figure('Name', '去噪方法比较', 'Position', [100 100 1200 800]);
subplot(3,1,1);
plot(A_Feed);
title('原始数据');
xlabel('样本点');
ylabel('值');

subplot(3,1,2);
plot(A_Feed_Wden);
title('小波去噪');
xlabel('样本点');
ylabel('值');

subplot(3,1,3);
plot(A_Feed_Smooth{2});
title(['平滑去噪(窗口=', num2str(window_sizes(2)), ')']);
xlabel('样本点');
ylabel('值');

%% 2.3 数据变换 - 归一化 (三行分布的箱线图)
simout_Z = zscore(simout);
simout_Nor = (simout - min(simout(:))) ./ (max(simout(:)) - min(simout(:)));

% 创建包含三个子图的图表，三行分布
figure('Name', '归一化方法比较', 'Position', [100 100 1200 900]);

% 原始数据箱线图
subplot(3,1,1);
boxplot(simout, 'PlotStyle', 'compact', 'Labels', cellstr(num2str((1:size(simout,2))')));
xtickangle(45);
title('原始数据');
ylabel('值');
xlabel('变量编号');

% Z-score归一化箱线图
subplot(3,1,2);
boxplot(simout_Z, 'PlotStyle', 'compact', 'Labels', cellstr(num2str((1:size(simout_Z,2))')));
xtickangle(45);
title('Z-score归一化');
ylabel('值');
xlabel('变量编号');

% Min-Max归一化箱线图
subplot(3,1,3);
boxplot(simout_Nor, 'PlotStyle', 'compact', 'Labels', cellstr(num2str((1:size(simout_Nor,2))')));
xtickangle(45);
title('Min-Max归一化');
ylabel('值');
xlabel('变量编号');

%% 3. 关联关系分析
R = corrcoef(simout_Nor);

figure('Name', '变量相关性热力图', 'Position', [100 100 1000 800]);
h = heatmap(R);
h.Title = '变量相关性热力图';
h.Colormap = jet;

threshold = 0.8;
strong_corr = abs(R) > threshold;
strong_corr = triu(strong_corr, 1);
[row, col] = find(strong_corr);

disp('强相关变量对:');
for i = 1:length(row)
    fprintf('变量%d和变量%d的相关系数: %.4f\n', row(i), col(i), R(row(i), col(i)));
end

selected_vars = unique([row(1:3); col(1:3)]);
figure('Name', '强相关变量散点图矩阵', 'Position', [100 100 1000 800]);
plotmatrix(simout_Nor(:, selected_vars));
title(['变量 ', num2str(selected_vars'), ' 的散点图矩阵']);

%% 4. 故障诊断
simout_lab1 = [simout_err1, ones(7201,1)];
simout_lab2 = [simout_err2, 2*ones(7201,1)];
simout_lab3 = [simout_err3, 3*ones(7201,1)];
simout_lab4 = [simout_err4, 4*ones(7201,1)];
simout_lab5 = [simout_err5, 5*ones(7201,1)];
simout_lab6 = [simout, 6*ones(7201,1)];

rng(1);
[trainIdx1, testIdx1] = splitData(7201, 0.7);
[trainIdx2, testIdx2] = splitData(7201, 0.7);
[trainIdx3, testIdx3] = splitData(7201, 0.7);
[trainIdx4, testIdx4] = splitData(7201, 0.7);
[trainIdx5, testIdx5] = splitData(7201, 0.7);
[trainIdx6, testIdx6] = splitData(7201, 0.7);

trainData = [simout_lab1(trainIdx1,:); simout_lab2(trainIdx2,:); ...
             simout_lab3(trainIdx3,:); simout_lab4(trainIdx4,:); ...
             simout_lab5(trainIdx5,:); simout_lab6(trainIdx6,:)];

testData = [simout_lab1(testIdx1,:); simout_lab2(testIdx2,:); ...
            simout_lab3(testIdx3,:); simout_lab4(testIdx4,:); ...
            simout_lab5(testIdx5,:); simout_lab6(testIdx6,:)];

trainData = trainData(randperm(size(trainData,1)),:);
testData = testData(randperm(size(testData,1)),:);

X_train = trainData(:,1:41);
Y_train = trainData(:,42);
X_test = testData(:,1:41);
Y_test = testData(:,42);

%% 4.2 分类器训练和评估
% 方法1: 逻辑回归
disp('===== 逻辑回归分类 =====');
[lr_model, lr_acc, lr_cm] = trainLogisticRegressionClassifier(X_train, Y_train, X_test, Y_test);
plotConfusionMatrix(lr_cm, {'故障1','故障2','故障3','故障4','故障5','正常'}, '逻辑回归混淆矩阵');

% 方法2: 优化后的SVM
disp('===== 优化后的SVM分类 =====');
[svm_model, svm_acc, svm_cm] = trainOptimizedSVMClassifier(X_train, Y_train, X_test, Y_test);
plotConfusionMatrix(svm_cm, {'故障1','故障2','故障3','故障4','故障5','正常'}, '优化SVM混淆矩阵');

% 方法3: 随机森林
disp('===== 随机森林分类 =====');
[rf_model, rf_acc, rf_cm] = trainRandomForestClassifier(X_train, Y_train, X_test, Y_test);
plotConfusionMatrix(rf_cm, {'故障1','故障2','故障3','故障4','故障5','正常'}, '随机森林混淆矩阵');

% 方法4: KNN分类器
disp('===== KNN分类 =====');
[knn_model, knn_acc, knn_cm] = trainKNNClassifier(X_train, Y_train, X_test, Y_test);
plotConfusionMatrix(knn_cm, {'故障1','故障2','故障3','故障4','故障5','正常'}, 'KNN混淆矩阵');

% 方法5: 梯度提升树(GBDT)
disp('===== 梯度提升树分类 =====');
[gbt_model, gbt_acc, gbt_cm] = trainGradientBoostingClassifier(X_train, Y_train, X_test, Y_test);
plotConfusionMatrix(gbt_cm, {'故障1','故障2','故障3','故障4','故障5','正常'}, '梯度提升树混淆矩阵');

% 显示所有分类器准确率比较
figure('Name', '分类器性能比较', 'Position', [100 100 1200 400]);
bar([lr_acc, svm_acc, rf_acc, knn_acc, gbt_acc]);
set(gca, 'XTickLabel', {'逻辑回归', 'SVM', '随机森林', 'KNN', '梯度提升树'});
ylabel('准确率');
title('不同分类器性能比较');
ylim([0 1.1]);
grid on;

% 在柱状图上显示准确率数值
text(1:5, [lr_acc, svm_acc, rf_acc, knn_acc, gbt_acc], ...
    num2str([lr_acc, svm_acc, rf_acc, knn_acc, gbt_acc]', '%.3f'),...
    'vert', 'bottom', 'horiz', 'center', 'FontWeight', 'bold');

%% 辅助函数定义
function [trainIdx, testIdx] = splitData(n, trainRatio)
    r = randperm(n);
    trainIdx = r(1:floor(n*trainRatio));
    testIdx = r(floor(n*trainRatio)+1:end);
end

function [model, acc, cm] = trainLogisticRegressionClassifier(X_train, Y_train, X_test, Y_test)
    % 逻辑回归分类器
    % 使用fitclinear实现多类逻辑回归
    t = templateLinear('Learner', 'logistic', 'Regularization', 'ridge');
    model = fitcecoc(X_train, Y_train, 'Learners', t, 'Coding', 'onevsall');
    
    % 预测
    Y_pred = predict(model, X_test);
    
    % 计算准确率和混淆矩阵
    acc = sum(Y_pred == Y_test) / length(Y_test);
    cm = confusionmat(Y_test, Y_pred);
    
    fprintf('逻辑回归准确率: %.2f%%\n', acc*100);
    
    % 可视化系数重要性
    if size(model.BinaryLearners{1}.Beta, 1) == size(X_train, 2)
        coef = zeros(size(X_train, 2), length(model.BinaryLearners));
        for i = 1:length(model.BinaryLearners)
            coef(:,i) = model.BinaryLearners{i}.Beta;
        end
        figure('Name', '逻辑回归系数重要性', 'Position', [100 100 1000 600]);
        bar(mean(abs(coef), 2));
        title('逻辑回归平均系数绝对值');
        xlabel('特征编号');
        ylabel('系数绝对值');
        grid on;
    end
end

function [model, acc, cm] = trainOptimizedSVMClassifier(X_train, Y_train, X_test, Y_test)
    % 优化后的SVM分类器
    t = templateSVM('Standardize', true, 'KernelFunction', 'rbf', ...
                   'KernelScale', 'auto', 'BoxConstraint', 1);
    
    % 使用fitcecoc进行多分类
    model = fitcecoc(X_train, Y_train, 'Learners', t, 'Coding', 'onevsall');
    
    % 预测
    Y_pred = predict(model, X_test);
    
    % 计算准确率和混淆矩阵
    acc = sum(Y_pred == Y_test) / length(Y_test);
    cm = confusionmat(Y_test, Y_pred);
    
    fprintf('优化SVM准确率: %.2f%%\n', acc*100);
end

function [model, acc, cm] = trainRandomForestClassifier(X_train, Y_train, X_test, Y_test)
    % 随机森林分类器
    model = TreeBagger(150, X_train, Y_train, 'Method', 'classification', ...
                      'OOBPrediction', 'on', 'MinLeafSize', 3);
    
    % 预测
    Y_pred = str2double(predict(model, X_test));
    
    % 计算准确率和混淆矩阵
    acc = sum(Y_pred == Y_test) / length(Y_test);
    cm = confusionmat(Y_test, Y_pred);
    
    fprintf('随机森林准确率: %.2f%%\n', acc*100);
end

function [model, acc, cm] = trainKNNClassifier(X_train, Y_train, X_test, Y_test)
    % KNN分类器
    model = fitcknn(X_train, Y_train, 'NumNeighbors', 5, ...
                   'Distance', 'euclidean', 'Standardize', true);
    
    % 预测
    Y_pred = predict(model, X_test);
    
    % 计算准确率和混淆矩阵
    acc = sum(Y_pred == Y_test) / length(Y_test);
    cm = confusionmat(Y_test, Y_pred);
    
    fprintf('KNN准确率: %.2f%%\n', acc*100);
end

function [model, acc, cm] = trainGradientBoostingClassifier(X_train, Y_train, X_test, Y_test)
    % 梯度提升树分类器
    t = templateTree('MaxNumSplits', 100, 'MinLeafSize', 5);
    
    model = fitcensemble(X_train, Y_train, ...
                        'Method', 'AdaBoostM2', ...
                        'NumLearningCycles', 200, ...
                        'Learners', t, ...
                        'LearnRate', 0.1);
    
    % 预测
    Y_pred = predict(model, X_test);
    
    % 计算准确率和混淆矩阵
    acc = sum(Y_pred == Y_test) / length(Y_test);
    cm = confusionmat(Y_test, Y_pred);
    
    fprintf('梯度提升树准确率: %.2f%%\n', acc*100);
end

function plotConfusionMatrix(cm, labels, titleStr)
    figure('Name', titleStr, 'Position', [100 100 800 600]);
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