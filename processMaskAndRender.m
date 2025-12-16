% processMaskAndRender.m - 复用函数：处理掩码、绘图、导出结果（原main函数的重复逻辑）
% 输入参数：所有后续逻辑需要用到的变量（从主函数传递）
% 适配新命名：
%   paramValues → limitBasicPlotParamVals（绘制limitBasicfunction的参数值）
%   alphaRange → holderCalcParamRange（Holder指数计算的参数范围）
%   paraName → holderParamName（参数名称，用于图注/Holder结果）
function processMaskAndRender(maskFuncName,  maskVector, controlPolygon, ...
    refinePlotParamVals,nSubdivisionTimesVec, diffOrder, limitBasicPlotParamVals, holderCalcParamRange, holderParamName, isPlotLimitBasicfunction, isPlotRefiningControlPolygon, isRenderHolderExponents, isSaveAsGrayscale)

% --------------- 原代码中 maskSupport 之后的逻辑（完整迁移+命名适配）---------------
% 1. 计算arity（细分阶数）
arity = sum(maskVector);

% 2. 计算掩码支持区间（原代码中该句是拆分边界，移到复用函数开头）
maskSupport = [-floor((length(maskVector)-1)/2), ceil((length(maskVector)-1)/2)];

% 3. 验证arity（原代码逻辑保留，确保鲁棒性）
is_integer = abs(arity - round(arity)) < 10^(-8);
is_valid_arity = is_integer && round(arity) >= 2;
if ~is_valid_arity
    error('The arity (%g) must be an integer greater than or equal to 2. Check your maskVector data.', arity);
end
arity = round(arity); % 确保arity是整数

% 4. 生成maskMatrix（按绘制limitBasicfunction的参数值列存储）
% 第一步：判断绘制limitBasicfunction的参数值是否为空，确定矩阵列数
if isempty(limitBasicPlotParamVals)
    colNum = 1;  % 空时仅1列（无参数场景）
else
    colNum = length(limitBasicPlotParamVals);  % 非空时按绘图参数值长度定列数
end

% 第二步：初始化掩码矩阵（行数=maskVector长度，列数=上述计算值）
maskMatrix = nan(length(maskVector), colNum);

% 第三步：分情况填充矩阵
currentMask = str2func(maskFuncName);   
if isempty(limitBasicPlotParamVals)
    % 空参数：调用无参的currentMask()，填充唯一列
    maskMatrix(:,1) = currentMask();
else
    % 非空参数：遍历每个绘图参数值，填充对应列（保持原逻辑）
    for i = 1:colNum
        maskMatrix(:,i) = currentMask(limitBasicPlotParamVals(i));
    end
end

% maskMatrix = maskMatrix(:,:); % 确保是矩阵格式（保留原逻辑）

% 5. 绘制limitBasicfunction图（关联绘制limitBasicfunction的参数值）
if isPlotLimitBasicfunction
    plotLimitBasicfunction(arity, maskFuncName, maskMatrix, maskSupport, diffOrder, limitBasicPlotParamVals, isSaveAsGrayscale);
end

% 6. 绘制细分后的极限曲线（添加条件判断，保留原逻辑）

if isPlotRefiningControlPolygon
    %plotRefiningControlCertainTimes(arity, maskFuncName, maskVector, controlPolygon, nSubdivisionTimes, isSaveAsGrayscale);
    plotRefiningControlCertainTimes(arity, maskFuncName, currentMask, controlPolygon, ...
    refinePlotParamVals, nSubdivisionTimesVec, isSaveAsGrayscale)
end

% 7. 生成Holder指数图（关联Holder指数计算的参数范围，适配新命名）
if isRenderHolderExponents
    plotHolderExponents(currentMask, {holderCalcParamRange},...
        'Arity', arity, ...
        'Precision', 1e-10, ...
        'HolderParamNames', {holderParamName},...
        'isSaveAsGrayscale', isSaveAsGrayscale);
end

end
% % processMaskAndRender.m - 复用函数：处理掩码、绘图、导出结果（原main函数的重复逻辑）
% % 输入参数：所有后续逻辑需要用到的变量（从主函数传递）
% function processMaskAndRender(currentMaskName, currentMask, maskVector, controlPolygon, ...
%     nSubdivisionTimes, diffOrder, paramValues, alphaRange, paraName,isPlotLimitBasicfunction, isPlotRefiningControlPolygon,isRenderHolderExponents,isSaveAsGrayscale)
% % --------------- 原代码中 maskSupport 之后的逻辑（完整迁移）---------------
% % 4. 计算arity（细分阶数）
% arity = sum(maskVector);
% % 1. 计算掩码支持区间（原代码中该句是拆分边界，移到复用函数开头）
% maskSupport = [-floor((length(maskVector)-1)/2), ceil((length(maskVector)-1)/2)];
% 
% % 2. 验证arity（原代码逻辑保留，确保鲁棒性）
% is_integer = abs(arity - round(arity)) < 10^(-8);
% is_valid_arity = is_integer && arity >= 2;
% if ~is_valid_arity
%     error('The arity (%g) must be an integer greater than or equal to 2. Check your maskVector data.', arity);
% end
% arity = round(arity); % 确保arity是整数
% 
% % 3. 生成maskMatrix（按paramValues列存储）
% % 第一步：判断paramValues是否为空，确定矩阵列数
% if isempty(paramValues)
%     colNum = 1;  % 空时仅1列
% else
%     colNum = length(paramValues);  % 非空时按参数长度定列数
% end
% 
% % 第二步：初始化掩码矩阵（行数=maskVector长度，列数=上述计算值）
% maskMatrix = nan(length(maskVector), colNum);
% 
% % 第三步：分情况填充矩阵
% if isempty(paramValues)
%     % 空参数：调用无参的currentMask()，填充唯一列
%     maskMatrix(:,1) = currentMask();
% else
%     % 非空参数：遍历每个参数，填充对应列（保持原逻辑）
%     for i = 1:colNum
%         maskMatrix(:,i) = currentMask(paramValues(i));
%     end
% end
% 
% % maskMatrix = maskMatrix(:,:); % 确保是矩阵格式
% 
% % 4. 绘制limitBasicfunction图
% if isPlotLimitBasicfunction
%     plotLimitBasicfunction(arity, currentMaskName, maskMatrix, maskSupport, diffOrder, paramValues,isSaveAsGrayscale);
% end
% 
% % 5. 绘制细分后的极限曲线（添加条件判断）
% if isPlotRefiningControlPolygon
%     plotRefiningControlCertainTimes(arity, currentMaskName, maskVector, controlPolygon, nSubdivisionTimes,isSaveAsGrayscale);
% end
% 
% % 6. 生成Holder指数图（添加条件判断）
% if isRenderHolderExponents
%     plotHolderExponents(currentMask, {alphaRange},...
%         'Arity', arity, ...
%         'Precision', 1e-10, ...
%         'ParamNames', {paraName},...
%         'isSaveAsGrayscale', isSaveAsGrayscale);
% end
% 
% end