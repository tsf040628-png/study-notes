function export_mnist_images_simple()
% 简单导出MNIST图片文件

fprintf('=== 导出MNIST原始图片 ===\n');

try
    % 加载MNIST数据集
    [XTrain, YTrain] = digitTrain4DArrayData;
    
    fprintf('数据集信息:\n');
    fprintf('  图像数量: %d\n', size(XTrain, 4));
    fprintf('  图像尺寸: %d x %d\n', size(XTrain, 1), size(XTrain, 2));
    
    % 创建输出目录
    output_dir = 'mnist_images';
    if ~exist(output_dir, 'dir')
        mkdir(output_dir);
    end
    
    % 导出图片
    fprintf('导出图片...\n');
    for i = 1:size(XTrain, 4)
        % 安全地获取图像数据
        if size(XTrain, 3) == 1
            % 灰度图像 (28x28x1xN)
            img = XTrain(:, :, 1, i);
        else
            % 可能是其他格式
            img = XTrain(:, :, i);
        end
        
        % 确保图像数据在正确范围内
        if isa(img, 'single') || isa(img, 'double')
            img = uint8(img * 255);
        end
        
        label = YTrain(i);
        filename = sprintf('mnist_%05d_%d.png', i, label);
        filepath = fullfile(output_dir, filename);
        imwrite(img, filepath);
    end
    
    fprintf('✓ MNIST图片导出完成！\n');
    fprintf('输出目录: %s\n', output_dir);
    fprintf('总图片数: %d\n', size(XTrain, 4));
    
catch ME
    fprintf('导出失败: %s\n', ME.message);
    fprintf('错误详情:\n');
    fprintf('  消息: %s\n', ME.message);
    if ~isempty(ME.stack)
        fprintf('  文件: %s\n', ME.stack(1).name);
        fprintf('  行号: %d\n', ME.stack(1).line);
    end
end

end