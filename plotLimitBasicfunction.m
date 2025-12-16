function figHandle = plotLimitBasicfunction(arity, currentMaskName, maskMatrix, maskSupport, diffOrder, paramValues,isSaveAsGrayscale)
% 绘制不同参数对应的极限基本函数
% 输入参数:
%   arity - 细分阶数
%   currentMaskName - 掩码名称，用于保存文件
%   maskMatrix - 掩码矩阵，每行对应不同参数的掩码向量
%   maskSupport - 掩码支持区间
%   diffOrder - 导数阶数，默认值为0
%   paramValues - 与掩码矩阵每行对应的参数值



% 确保paramValues存在且与maskMatrix行数匹配
% 适配maskMatrix列数（含paramValues为空时仅1列的场景）
if nargin < 6
    paramValues = 1:size(maskMatrix, 2);  
elseif isempty(paramValues)
    % 若用户传入空paramValues，强制适配为1列的索引
    paramValues = [1];
    % 同步校验maskMatrix列数是否为1（与前序空paramValues逻辑一致）
    if size(maskMatrix, 2) ~= 1
        error('传入空paramValues时，maskMatrix必须为1列（当前列数：%d）', size(maskMatrix, 2));
    end
elseif length(paramValues) ~= size(maskMatrix, 2)
    error('paramValues的长度必须与maskMatrix的列数相同（当前maskMatrix列数：%d，paramValues长度：%d）', ...
        size(maskMatrix, 2), length(paramValues));
end
% 设置diffOrder的默认值
if nargin < 5
    diffOrder = 0;
end

% 将掩码矩阵转换为数值矩阵
maskMatrix = double(maskMatrix);
numCurves = size(maskMatrix, 2);  % 曲线数量

% 增加更多线型和颜色选项，仅用这两种属性区分曲线
lineStyles = {'-', '--', '-.', ':', '-', '--', '-.', ':'};  % 重复组合以支持更多曲线
colors = [
    0         0.4470    0.7410;  % 蓝色
    0.8500    0.3250    0.0980;  % 橙色
    0.9290    0.6940    0.1250;  % 黄色
    0.4940    0.1840    0.5560;  % 紫色
    0.4660    0.6740    0.1880;  % 绿色
    0.3010    0.7450    0.9330;  % 青色
    0.6350    0.0780    0.1840;  % 红色
    0.4000    0.4000    0.4000   % 灰色
];

% 创建图形
fig = figure;
ax = axes('Parent', fig);
hold(ax, 'on');

% 循环每条曲线
for i = 1:numCurves
    maskVector = trimLeadingTrailingZeros(maskMatrix(:,i));
    
    % 检查掩码和是否为arity
    if abs(sum(maskVector) - arity) > 1e-5
        fprintf('第%d行掩码的和为%g,不等于arity %g\n', i, sum(maskVector), arity);
        fprintf('掩码向量: %s\n', mat2str(maskVector));
        error('掩码的和不为arity');
    end
    
    % 获取细分符号
    S = getS('a', maskVector, 'M', arity);
    
    % 计算极限基本函数
    iterationTimes = 9;
    cc = blf(S, 'iteration', iterationTimes, 'plot', 0, 'diff', diffOrder);
    
    % 计算x轴范围和y轴缩放因子
    symmetricMaskSupport = maskSupport-mean(maskSupport);
    x = linspace(symmetricMaskSupport(1)/(arity-1), symmetricMaskSupport(2)/(arity-1), length(cc.c));
    scaleFactor = 1 / arity^(iterationTimes * diffOrder);
    
    % 选择线型和颜色（循环使用组合）
    styleIdx = mod(i-1, length(lineStyles)) + 1;
    colorIdx = mod(i-1, size(colors, 1)) + 1;
    
    % 绘制曲线 - 仅使用线型和颜色区分，不使用标记
    plot(x, cc.c / scaleFactor, ...
         'LineWidth', 1.5, ...  % 稍加粗线条以增强区分度
         'LineStyle', lineStyles{styleIdx}, ...
         'Color', colors(colorIdx, :), ...
         'DisplayName', createParamLabel(paramValues(i)));
end

% 将y轴移至x=0处
ax.XAxisLocation = 'origin';
ax.YAxisLocation = 'origin';

% 显示网格
grid on;

% 设置轴标签
xlabel('x');
ylabel('y');

% 调整坐标范围以显示完整曲线
xlim([symmetricMaskSupport(1)/(arity-1), symmetricMaskSupport(2)/(arity-1)]);
ylim auto;

% 如果有多个参数，添加图例
if numCurves > 1
    legend('Location', 'best');
end

hold(ax, 'off');
% figHandle = gcf;

% % 保存图形
% formats = {'emf', 'pdf'};
% for i = 1:length(formats)
%     format = formats{i};
%     exportgraphics(figHandle, ['limitBasicFunction_', currentMaskName, '.', format], 'ContentType', 'vector');
% end


figHandle = gcf;

% 1. 定义保存参数（根据你的需求修改）
savePrefix = [    'limitBasicFunction_',      currentMaskName,               
];
formats = {'emf', 'pdf'};  % 你需要的保存格式

% 2. 调用封装函数（核心！一行搞定灰度保存）
% 方式1：所有线统一灰度（默认深灰色 0.3，可调整）
if isSaveAsGrayscale
    saveFigureWithGrayscale(figHandle, savePrefix, formats, isSaveAsGrayscale, ...
    'GrayValue', 0.3);  % 0.2=更深灰，0.7=更浅灰（0~1之间）
else
    for i = 1:length(formats)
        format = formats{i};
        exportgraphics(figHandle, ['limitBasicFunction_', currentMaskName, '.', format], 'ContentType', 'vector');
    end

end
end

% 辅助函数：创建参数标签
function label = createParamLabel(value)
    % 根据参数类型创建合适的标签
    if isinteger(value) || value == round(value)
        label = sprintf('参数 = %d', value);
        %xlabel(['$', latexHolderParamName, '$'], 'Interpreter', interpreter, 'FontSize', 12);
    else
        label = sprintf('参数 = %.1f', value);
    end
end




