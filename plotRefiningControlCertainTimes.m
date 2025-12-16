
function plotRefiningControlCertainTimes(arity, currentMaskName, currentMask, controlPolygon, ...
    refinePlotParamVals, nSubdivisionTimesVec, isSaveAsGrayscale)
%作者 Qi，qiwf@lnnu.edu.cn
%修改时间：2025年12月14日
%
% 功能：支持单参数/多参数场景的细分曲线绘制
% 输入参数：
%   arity: 细分的进制数
%   currentMaskName: 掩码名称（用于保存文件）
%   currentMask: 函数句柄，生成掩码向量
%   controlPolygon: 控制多边形数据
%   refinePlotParamVals: 参数值向量（空=[无参数]，非空=[多参数]）
%   nSubdivisionTimesVec: 细分次数向量（与参数个数对应）
%   isSaveAsGrayscale: 是否保存为灰度图

%% 第一步：参数检查与默认值设置
if nargin < 7 || isempty(isSaveAsGrayscale)
    isSaveAsGrayscale = false;
end
if nargin < 6 || isempty(nSubdivisionTimesVec)
    nSubdivisionTimesVec = 5;  % 默认5次细分
end
if nargin < 5 || isempty(refinePlotParamVals)
    refinePlotParamVals = [];  % 无参数场景
end
if nargin < 4 || isempty(controlPolygon)
    controlPolygon = load('controlPolygonData\zhexianCurve.txt');
end
if nargin < 3
    error('至少需要3个参数 (arity, currentMaskName, currentMask)');
end

%% 第二步：确定参数数量并生成掩码矩阵
if isempty(refinePlotParamVals)
    % 场景A：无参数
    colNum = 1;
    maskVector = currentMask();  % 调用无参函数
    maskMatrix = maskVector(:);  % 转为列向量
else
    % 场景B：有参数
    colNum = length(refinePlotParamVals);
    maskVector = currentMask(refinePlotParamVals(1));  % 先获取一个看长度
    maskMatrix = nan(length(maskVector), colNum);
    
    % 填充掩码矩阵
    for i = 1:colNum
        maskMatrix(:,i) = currentMask(refinePlotParamVals(i));
    end
end

%% 第三步：统一细分次数向量
if isscalar(nSubdivisionTimesVec)
    nSubdivisionTimesVec = repmat(nSubdivisionTimesVec, 1, colNum);
elseif length(nSubdivisionTimesVec) ~= colNum
    error('细分次数向量长度(%d)必须与参数个数(%d)匹配', ...
        length(nSubdivisionTimesVec), colNum);
end

%% 第四步：定义颜色和线型（用于多参数场景）
colorMap = lines(colNum);  % 自动生成区分度高的颜色
lineStyles = {'-',  '-.', ':','--'};  % 循环使用线型
lineWidths = [1.5, 1.8, 2.0, 2.2];    % 循环使用线宽

%% 第五步：执行细分并绘图
figure; hold on;

% 绘制原始控制多边形（蓝色虚线）
% plot([controlPolygon(:,1); controlPolygon(1,1)], ...
%      [controlPolygon(:,2); controlPolygon(1,2)], 'b--', 'LineWidth', 1.2);
% plot([controlPolygon(:,1); controlPolygon(1,1)], ...
%      [controlPolygon(:,2); controlPolygon(1,2)], 'ro', 'MarkerSize', 6);
 plot([controlPolygon(:,1); controlPolygon(1,1)], ...
     [controlPolygon(:,2); controlPolygon(1,2)], 'b--o', 'LineWidth', 1.2, ...
     'MarkerEdgeColor', 'r',  'MarkerSize', 6);
% 对每个参数值进行细分
legendEntries = {};
for iParam = 1:colNum
    % 获取当前参数的掩码和细分次数
    currentMaskVector = maskMatrix(:, iParam);
    currentSubdivTimes = nSubdivisionTimesVec(iParam);
    
    % 调用核心细分函数
    refinedCurve = subdivisionCore(arity, currentMaskVector, controlPolygon, currentSubdivTimes);
    
    % 选择线型和颜色
    lineStyle = lineStyles{mod(iParam-1, length(lineStyles)) + 1};
    lineWidth = lineWidths(mod(iParam-1, length(lineWidths)) + 1);
    
    % 绘制细分曲线
    plot([refinedCurve(:,1); refinedCurve(1,1)], ...
        [refinedCurve(:,2); refinedCurve(1,2)], ...
                 'Color', colorMap(iParam,:), 'LineStyle', lineStyle, ...
                 'LineWidth', lineWidth);
            % 生成图例标签
            if iParam == 1
                legendEntries{end+1} = '控制多边形'; % 添加控制多边形的图例
            end
            legendEntries{end+1} = sprintf('参数=%.3f, 细分%d次', ...
                refinePlotParamVals(iParam), currentSubdivTimes);
        end

        % 添加图例并确保线型与绘图一致
        legendHandle = legend(legendEntries, 'Location', 'best');
        legendChildren = findobj(legendHandle, 'Type', 'Line');
        for i = 1:length(legendChildren)
            set(legendChildren(i), 'LineStyle', lineStyles{mod(i-1, length(lineStyles)) + 1}, ...
                'LineWidth', lineWidths(mod(i-1, length(lineWidths)) + 1));
        end

axis off;
hold off;

%% 第六步：保存图形
figHandle = gcf;
if colNum == 1
    % 单参数：显示具体细分次数
    subdivSuffix = sprintf('Subdivision%dTimes', nSubdivisionTimesVec(1));
else
    % 多参数：显示参数范围
    subdivSuffix = sprintf('MultiParam%dto%d', ...
        min(nSubdivisionTimesVec), max(nSubdivisionTimesVec));
end

% 生成保存前缀（修复字符串拼接）
savePrefix = ['refinedControlPolygon_', currentMaskName, '_', subdivSuffix];
formats = {'emf', 'pdf'};  % 你需要的保存格式

if isSaveAsGrayscale
    saveFigureWithGrayscale(figHandle, savePrefix, formats, isSaveAsGrayscale, ...
        'GrayValue', 0.3);
else
    for i = 1:length(formats)
        format = formats{i};
        exportgraphics(figHandle, [savePrefix, '.', format], 'ContentType', 'vector');
    end
end

end

%% 核心细分函数（从原函数提取）
function refinedCurve = subdivisionCore(arity, maskVector, controlPolygon, nSubdivisionTimes)
    noForwardPoint = 0;
    coarseCurve = controlPolygon;
    maskVector = trimLeadingTrailingZeros(maskVector);
    lengthOfMaskVector = length(maskVector);
    circularNumber = ceil((lengthOfMaskVector+1)/4);
    centerNumber = ceil((lengthOfMaskVector-1)/2+1);
    
    coarseCurve = circularSignal(coarseCurve, circularNumber);
    [~, nColumns] = size(coarseCurve);
    coarseCurve = upsample(coarseCurve, arity);
    
    locationX1 = centerNumber + (arity*circularNumber+1) - 1;
    locationXEnd = (lengthOfMaskVector-centerNumber+1) + (arity*circularNumber+1) - 1;
    
    for itimes = 1:nSubdivisionTimes
        for iColumns = 1:nColumns
            temp = conv(maskVector, coarseCurve(:,iColumns));
            contourCurveDataReconstructedTemp(:,iColumns) = ...
                temp(locationX1-(arity)+1+noForwardPoint : end-(locationXEnd-1));
        end
        contourCurveDataReconstructed = contourCurveDataReconstructedTemp;
        contourCurveDataReconstructedTemp = circularSignal(contourCurveDataReconstructedTemp, circularNumber);
        coarseCurve = upsample(contourCurveDataReconstructedTemp, arity);
        clear contourCurveDataReconstructedTemp
    end
    
    refinedCurve = contourCurveDataReconstructed;
end

%% 辅助函数（保持原有实现）
function x = circularSignal(x, circularNumber)
    if circularNumber == 0, return; end
    n = size(x, 1);
    leftRepeats = ceil(circularNumber / n);
    leftFull = repmat(x, leftRepeats, 1);
    leftStart = size(leftFull, 1) - circularNumber + 1;
    leftExt = leftFull(leftStart:end, :);
    rightRepeats = ceil(circularNumber / n);
    rightFull = repmat(x, rightRepeats, 1);
    rightExt = rightFull(1:circularNumber, :);
    x = [leftExt; x; rightExt];
end

function y = upsample(x, arity)
    [mRows, nColumns] = size(x);
    flag = 0;
    if mRows > nColumns
        flag = 1;
        x = x';
    end
    [mRows, ~] = size(x);
    for iRows = 1:mRows
        y(iRows,:) = upsampleOneRow(x(iRows,:), arity);
    end
    if flag == 1
        y = y';
    end
end

function y = upsampleOneRow(x, arity)
    L = length(x);
    y = [x; zeros(arity-1, L)];
    y = y(:).';
    y = y(1:arity*L-(arity-1));
end

% function plotRefiningControlCertainTimes(arity, currentMaskName, maskVector, controlPolygon, nSubdivisionTimes,isSaveAsGrayscale)
% %作者 Qi，qiwf@lnnu.edu.cn
% %修改时间：2023年12月26日
% 
% % 检查输入参数并设置默认值
% if nargin < 4 || isempty(nSubdivisionTimes)
%     nSubdivisionTimes = 5;
% end
% if nargin < 3 || isempty(controlPolygon)
%     controlPolygon = load('controlPolygonData\zhexianCurve.txt');
% end
% if nargin < 2 || isempty(maskVector)
%     error('At least 2 parameters (arity and maskVector) are required.');
% end
% 
% noForwardPoint = 0;
% coarseCurve = controlPolygon;
% maskVector = trimLeadingTrailingZeros(maskVector);
% lengthOfMaskVector = length(maskVector);
% circularNumber = ceil((lengthOfMaskVector+1)/4); % Corrected from lengthH to lengthOfMaskVector
% 
% centerNumber = ceil((lengthOfMaskVector-1)/2+1); %注意，对偶数长序列不兼容！有时候需要人工置顶 比如对 Chaikin算法 为0
% %warndlg('%注意，对偶数长序列不兼容！有时候需要人工处理centerNumber 比如对 Chaikin算法 为0');
% coarseCurve = circularSignal(coarseCurve,circularNumber ) ;
% [~, nColumns] = size(coarseCurve);
% coarseCurve = upsample(coarseCurve,arity);
% locationX1 = centerNumber+(arity*circularNumber+1)-1;%做卷积运算时 对x1作用的在卷积序列位置，前去locationX1-(arity)个
% locationXEnd =  (lengthOfMaskVector-centerNumber+1)+(arity*circularNumber+1)-1;%做卷积运算时 对x_end作用的在卷继续列位置
% for itimes = 1:nSubdivisionTimes
%     for iColumns = 1:nColumns
%         clear temp
%         temp = conv(maskVector,coarseCurve(:,iColumns) );
%         %remark：在x1左边加入arity-1个点。xn不加点。如果x1旁也不加点，在temp的下标取locationX1，而不是locationX1-(arity)+1
%         %这种情形发生在画尺度函数时的情形！
%         contourCurveDataReconstructedTemp(:,iColumns) = temp(locationX1-(arity)+1 + noForwardPoint:end-(locationXEnd-1) );
%     end
%     contourCurveDataReconstructed = contourCurveDataReconstructedTemp;
%     contourCurveDataReconstructedTemp = circularSignal(contourCurveDataReconstructedTemp,circularNumber ) ;
%     coarseCurve = upsample(contourCurveDataReconstructedTemp,arity);
%     clear contourCurveDataReconstructedTemp
% 
% end
% 
% 
% figure,plot([controlPolygon(:,1);controlPolygon(1,1)],[controlPolygon(:,2);controlPolygon(1,2)],'b--');
% hold on
% plot([controlPolygon(:,1);controlPolygon(1,1)],[controlPolygon(:,2);controlPolygon(1,2)],'ro')
% %  plot(contourCurveDataReconstructed(:,1),contourCurveDataReconstructed(:,2),'r*');
% %plot([contourCurveDataReconstructed(:,1);contourCurveDataReconstructed(1,1)],[contourCurveDataReconstructed(:,2);contourCurveDataReconstructed(1,2)],'r');
% plot([contourCurveDataReconstructed(:,1);contourCurveDataReconstructed(1,1)],[contourCurveDataReconstructed(:,2);contourCurveDataReconstructed(1,2)],'r');
% % plot([contourCurveDataReconstructed(:,1);contourCurveDataReconstructed(1,1)],[contourCurveDataReconstructed(:,2);contourCurveDataReconstructed(1,2)],'r');
% % axis([0 450 0 450])
% axis off
% hold off
% 
% figHandle = gcf;
% 
% % 1. 定义保存参数（根据你的需求修改）
% savePrefix = [    'refinedControlPolygon',      currentMaskName,  'Subdivision', num2str(nSubdivisionTimes),      'Times'                
% ];
% formats = {'emf', 'pdf'};  % 你需要的保存格式
% 
% % 2. 调用封装函数（核心！一行搞定灰度保存）
% % 方式1：所有线统一灰度（默认深灰色 0.3，可调整）
% if isSaveAsGrayscale
%     saveFigureWithGrayscale(figHandle, savePrefix, formats, isSaveAsGrayscale, ...
%     'GrayValue', 0.3);  % 0.2=更深灰，0.7=更浅灰（0~1之间）
% else
%     for i = 1:length(formats)
%         format = formats{i};
%         exportgraphics(figHandle, ['refinedControlPolygon', currentMaskName,'Subdivision', num2str(nSubdivisionTimes),'Times.', format], 'ContentType', 'vector');
%     end
% end
% end
% 
% % function x = circularSignal(x,circularNumber )
% % 
% % x = [x(end-circularNumber+1:end, :) ;x; x(1:circularNumber,: )];
% function x = circularSignal(x, circularNumber)
%     if circularNumber == 0, return; end
% 
%     n = size(x, 1);
% 
%     % 生成左侧延拓
%     leftRepeats = ceil(circularNumber / n);
%     leftFull = repmat(x, leftRepeats, 1);
%     leftStart = size(leftFull, 1) - circularNumber + 1;
%     leftExt = leftFull(leftStart:end, :);
% 
%     % 生成右侧延拓  
%     rightRepeats = ceil(circularNumber / n);
%     rightFull = repmat(x, rightRepeats, 1);
%     rightExt = rightFull(1:circularNumber, :);
% 
%     % 合并
%     x = [leftExt; x; rightExt];
% end
% 
% 
% 
% function y = upsample(x,arity)
% % y = upsample(x) inserts zeros between each term in the row vector x.
% %  for example:   [1 0 2 0 3 0] = upsample([1 2 3]).   csb 3/1/93.
% [mRows, nColumns] = size(x); flag = 0;
% if mRows >nColumns
%     flag = 1;
%     x = x';
% end
% [mRows, ~] = size(x);
% for iRows = 1:mRows
%     y(iRows,:) = upsampleOneRow(x(iRows,:),arity);
% end
% if flag == 1
%     y =y';
% end
% end
% function y = upsampleOneRow(x,arity)
% %  for example:   [1 0 2 0 3 0] = upsample([1 2 3]).   csb 3/1/93.
% L = length(x);
% y = [x;zeros(arity-1,L)]; y = y(:).';
% y = y( 1:arity*L- (arity-1)   );
% end