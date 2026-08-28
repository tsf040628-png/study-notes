clear; clc; close all;

%% 1. 数据读取与预处理
data = readtable('data.xlsx', 'Sheet', 'Sheet2');
X = table2array(data(:, {'x1','x2','x3','x4','x5'}));
Y = data.target;

% 划分训练集和测试集（80%训练，20%测试）
rng(1); % 固定随机种子
cv = cvpartition(length(Y), 'HoldOut', 0.2);
X_train = X(cv.training,:);
Y_train = Y(cv.training);
X_test = X(cv.test,:);
Y_test = Y(cv.test);

% 数据标准化
[Z_train, mu, sigma] = zscore(X_train);
X_train_norm = Z_train;
X_test_norm = (X_test - mu) ./ sigma;

% 添加截距项用于OLS
X_train_ols = [ones(size(X_train_norm,1),1), X_train_norm];
X_test_ols = [ones(size(X_test_norm,1),1), X_test_norm];

%% 2. OLS回归
beta_ols = regress(Y_train, X_train_ols);
Y_pred_ols = X_test_ols * beta_ols;

% 计算指标
mse_ols = mean((Y_test - Y_pred_ols).^2);
rmse_ols = sqrt(mse_ols);
mae_ols = mean(abs(Y_test - Y_pred_ols));
mape_ols = mean(abs((Y_test - Y_pred_ols)./Y_test)) * 100;
r2_ols = 1 - sum((Y_test - Y_pred_ols).^2)/sum((Y_test - mean(Y_test)).^2);

disp('OLS结果:');
disp(['MSE: ', num2str(mse_ols), '  RMSE: ', num2str(rmse_ols), ...
      '  MAE: ', num2str(mae_ols), '  MAPE: ', num2str(mape_ols), ...
      '  R²: ', num2str(r2_ols)]);

%% 3. 岭回归（兼容所有MATLAB版本）
lambda = logspace(-3,5,50); 
beta_ridge = zeros(size(X_train_norm,2)+1, length(lambda));

% 计算所有lambda对应的系数
for i = 1:length(lambda)
    beta_ridge(:,i) = ridge(Y_train, X_train_norm, lambda(i), 0);
end

% 预测并选择最佳lambda
mse_ridge = zeros(length(lambda),1);
for i = 1:length(lambda)
    Y_pred = X_test_norm * beta_ridge(2:end,i) + beta_ridge(1,i);
    mse_ridge(i) = mean((Y_test - Y_pred).^2);
end

[~, idx] = min(mse_ridge);
best_lambda_ridge = lambda(idx);
Y_pred_ridge = X_test_norm * beta_ridge(2:end,idx) + beta_ridge(1,idx);

% 计算指标（统一命名规范）
mse_ridge_final = mean((Y_test - Y_pred_ridge).^2);
rmse_ridge = sqrt(mse_ridge_final);
mae_ridge = mean(abs(Y_test - Y_pred_ridge));
mape_ridge = mean(abs((Y_test - Y_pred_ridge)./Y_test)) * 100;
r2_ridge = 1 - sum((Y_test - Y_pred_ridge).^2)/sum((Y_test - mean(Y_test)).^2);

disp('岭回归结果:');
disp(['最佳lambda: ', num2str(best_lambda_ridge)]);
disp(['MSE: ', num2str(mse_ridge_final), '  RMSE: ', num2str(rmse_ridge), ...
      '  MAE: ', num2str(mae_ridge), '  MAPE: ', num2str(mape_ridge), ...
      '  R²: ', num2str(r2_ridge)]);

%% 4. LASSO回归
[beta_lasso, fitinfo] = lasso(X_train_norm, Y_train, 'Lambda', lambda);

% 预测并选择最佳lambda
mse_lasso = fitinfo.MSE;
[~, idx] = min(mse_lasso);
best_lambda_lasso = lambda(idx);
Y_pred_lasso = X_test_norm * beta_lasso(:,idx) + fitinfo.Intercept(idx);

% 计算指标
mse_lasso_final = mean((Y_test - Y_pred_lasso).^2);
rmse_lasso = sqrt(mse_lasso_final);
mae_lasso = mean(abs(Y_test - Y_pred_lasso));
mape_lasso = mean(abs((Y_test - Y_pred_lasso)./Y_test)) * 100;
r2_lasso = 1 - sum((Y_test - Y_pred_lasso).^2)/sum((Y_test - mean(Y_test)).^2);

disp('LASSO结果:');
disp(['最佳lambda: ', num2str(best_lambda_lasso)]);
disp(['MSE: ', num2str(mse_lasso_final), '  RMSE: ', num2str(rmse_lasso), ...
      '  MAE: ', num2str(mae_lasso), '  MAPE: ', num2str(mape_lasso), ...
      '  R²: ', num2str(r2_lasso)]);
disp('LASSO系数:');
disp(beta_lasso(:,idx)');

%% 5. SVR模型
% 线性核SVR
svm_linear = fitrsvm(X_train_norm, Y_train, 'KernelFunction','linear', ...
                    'Standardize',false);
Y_pred_svr_linear = predict(svm_linear, X_test_norm);

% RBF核SVR
svm_rbf = fitrsvm(X_train_norm, Y_train, 'KernelFunction','rbf', ...
                 'KernelScale','auto', 'Standardize',false);
Y_pred_svr_rbf = predict(svm_rbf, X_test_norm);

% 计算指标函数
calc_metrics = @(Yp) [mean((Y_test-Yp).^2), sqrt(mean((Y_test-Yp).^2)), ...
                      mean(abs(Y_test-Yp)), mean(abs((Y_test-Yp)./Y_test))*100, ...
                      1 - sum((Y_test-Yp).^2)/sum((Y_test-mean(Y_test)).^2)];

metrics_linear = calc_metrics(Y_pred_svr_linear);
metrics_rbf = calc_metrics(Y_pred_svr_rbf);

disp('SVR（线性核）结果:');
disp(['MSE: ', num2str(metrics_linear(1)), '  RMSE: ', num2str(metrics_linear(2)), ...
      '  MAE: ', num2str(metrics_linear(3)), '  MAPE: ', num2str(metrics_linear(4)), ...
      '  R²: ', num2str(metrics_linear(5))]);

disp('SVR（RBF核）结果:');
disp(['MSE: ', num2str(metrics_rbf(1)), '  RMSE: ', num2str(metrics_rbf(2)), ...
      '  MAE: ', num2str(metrics_rbf(3)), '  MAPE: ', num2str(metrics_rbf(4)), ...
      '  R²: ', num2str(metrics_rbf(5))]);

%% 6. 模型比较与可视化
% 确定最佳SVR核
if metrics_linear(5) > metrics_rbf(5)
    best_svr_kernel = 'linear';
    Y_pred_best_svr = Y_pred_svr_linear;
else
    best_svr_kernel = 'rbf';
    Y_pred_best_svr = Y_pred_svr_rbf;
end

% 模型性能对比表
model_names = {'OLS', 'Ridge', 'LASSO', 'SVR_Linear', 'SVR_RBF'};
metrics = [mse_ols, rmse_ols, mae_ols, mape_ols, r2_ols;
           mse_ridge_final, rmse_ridge, mae_ridge, mape_ridge, r2_ridge;
           mse_lasso_final, rmse_lasso, mae_lasso, mape_lasso, r2_lasso;
           metrics_linear;
           metrics_rbf];

% 改进的模型对比可视化
figure('Position', [100,100,800,400]); % 调整画布大小

% 1. 改用横向条形图（更清晰对比小差异）
subplot(1,2,1);
bh = barh(metrics(:,5), 'FaceColor',[0.2 0.6 0.8]);
set(gca, 'YTickLabel', model_names, 'FontSize',10);
xlabel('R²值');
title('模型R²对比（横向条形图）');
xlim([0.7 0.9]); % 聚焦高R²区间
grid on;

% 2. 添加数值标签
for i = 1:length(bh.XData)
    text(metrics(i,5)+0.005, i, sprintf('%.3f', metrics(i,5)), ...
        'VerticalAlignment','middle', 'FontSize',9);
end

% 3. 增加差异放大图（子图）
subplot(1,2,2);
stem(metrics(:,5), 'filled', 'LineWidth',2, 'MarkerSize',8);
set(gca, 'XTick',1:length(model_names), 'XTickLabel',model_names);
ylabel('R²值');
title('R²差异放大图');
ylim([min(metrics(:,5))-0.01, max(metrics(:,5))+0.01]); % 自动适应范围
grid on;


% LASSO正则化路径
figure;
plot(lambda, beta_lasso, 'LineWidth',1.5);
xlabel('Lambda'); ylabel('系数值');
title('LASSO正则化路径');
set(gca, 'XScale','log');
grid on;

% 最佳SVR残差图
figure;
scatter(Y_pred_best_svr, Y_pred_best_svr - Y_test);
hold on;
plot([min(Y_pred_best_svr) max(Y_pred_best_svr)], [0 0], 'r--');
xlabel('预测值');
ylabel('残差');
title(['最佳SVR模型(' best_svr_kernel '核) - 残差图']);
grid on;

% 预测值 vs 真实值图
figure;
scatter(Y_test, Y_pred_best_svr);
hold on;
plot([min(Y_test) max(Y_test)], [min(Y_test) max(Y_test)], 'k--');
xlabel('真实值');
ylabel('预测值');
title(['最佳SVR模型(' best_svr_kernel '核) - 预测效果']);
grid on;