function plotHolderExponents(maskFunction, holderCalcParamRanges, varargin)
% plotHolderExponents 生成细分格式的Hölder指数图（单/双/三参数+无参数场景）
%
% 输入参数：
%   maskFunction      - 掩码函数句柄（如 @maskSixPointsArity6Zhong）
%   holderCalcParamRanges - Holder指数计算的参数范围（cell数组）
%                          示例：{-3:0.05:3}（单参数）、{-3:0.05:3, 0:0.1:1}（双参数）、{}（无参数）
%
% 可选参数（名称-值对）：
%   'Arity'           - 细分阶数，默认6
%   'ExcludePoints'   - 需排除的计算点，默认空
%   'Title'           - 图表标题，默认基于掩码名自动生成
%   'OutputPrefix'    - 输出文件前缀，默认基于掩码名自动生成
%   'Precision'       - 计算精度，默认1e-12
%   'HolderParamNames'- Holder指数的参数名称cell数组
%                       示例：{'omega', 'mu'}、{'alpha', 'beta', 'lambda'}
%   'UseLaTeX'        - 是否用LaTeX渲染参数名，默认true
%   'SaveFigures'     - 是否保存图片，默认true
%   'yAxisLabel'      - y轴标签，默认空
%   'isSaveAsGrayscale' - 是否灰度保存图片，默认false

% 解析输入参数
p = inputParser;
p.addRequired('maskFunction', @(x) isa(x, 'function_handle'));
p.addRequired('holderCalcParamRanges', @iscell);  % 适配新命名
p.addParameter('Arity', 6, @isnumeric);
p.addParameter('ExcludePoints', [], @isnumeric);
p.addParameter('Title', '', @ischar);
p.addParameter('OutputPrefix', '', @ischar);
p.addParameter('Precision', 1e-12, @isnumeric);
p.addParameter('HolderParamNames', {}, @iscell);  % 适配新命名
p.addParameter('yAxisLabel','',@ischar);
p.addParameter('UseLaTeX', true, @islogical);
p.addParameter('SaveFigures', true, @islogical);
p.addParameter('isSaveAsGrayscale', false, @islogical);
p.parse(maskFunction, holderCalcParamRanges, varargin{:});

% 提取参数（适配新命名）
maskFunc = p.Results.maskFunction;
holderCalcParamRanges = p.Results.holderCalcParamRanges;
arity = p.Results.Arity;
excludePoints = p.Results.ExcludePoints;
customTitle = p.Results.Title;
outputPrefix = p.Results.OutputPrefix;
precision = p.Results.Precision;
holderParamNames = p.Results.HolderParamNames;  % 适配新命名
useLaTeX = p.Results.UseLaTeX;
saveFigures = p.Results.SaveFigures;
yAxisLabel = p.Results.yAxisLabel;
isSaveAsGrayscale = p.Results.isSaveAsGrayscale;

% 统计有效参数数量（适配空参数/含空元素的cell数组）
if iscell(holderCalcParamRanges)
    numParams = 0;
    for i = 1:length(holderCalcParamRanges)
        if ~isempty(holderCalcParamRanges{i})
            numParams = numParams + 1;
        end
    end
else
    if isempty(holderCalcParamRanges)
        numParams = 0;
    else
        numParams = length(holderCalcParamRanges);
    end
end

% 补全参数名称（适配语义化命名）
if isempty(holderParamNames)
    holderParamNames = cell(1, numParams);
    for i = 1:numParams
        holderParamNames{i} = sprintf('HolderParam%d', i);  % 替换为语义化名称
    end
elseif length(holderParamNames) < numParams
    for i = length(holderParamNames)+1:numParams
        holderParamNames{i} = sprintf('HolderParam%d', i);
    end
end

% 转换为LaTeX格式（适配新命名）
if useLaTeX
    latexHolderParamNames = cell(size(holderParamNames));
    for i = 1:length(holderParamNames)
        latexHolderParamNames{i} = toLatex(holderParamNames{i});
    end
else
    latexHolderParamNames = holderParamNames;
end

% 关闭旧进度条
delete(findall(0,'type','figure','tag','TMWWaitbar'));

% 生成默认标题/输出前缀
[~, maskFuncName] = fileparts(func2str(maskFunc));
if isempty(customTitle)
    customTitle = sprintf('Subdivision Function Hölder Exponent Plot');
end
if isempty(outputPrefix)
    outputPrefix = sprintf('HolderExponent_%s', maskFuncName);
elseif ~contains(outputPrefix, maskFuncName)
    outputPrefix = [outputPrefix, '_', maskFuncName];
end

% 参数数量校验
if numParams > 3
    error('Currently does not support more than 3 parameters');
end

% 分场景处理（适配新命名）
if numParams == 0
    processZeroParamCase(maskFunc, arity, precision, outputPrefix);
elseif numParams == 1
    processOneParamCase(maskFunc, holderCalcParamRanges{1}, excludePoints, arity, customTitle, outputPrefix, precision, ...
        holderParamNames{1}, latexHolderParamNames{1}, useLaTeX, saveFigures, maskFuncName, yAxisLabel, isSaveAsGrayscale);
elseif numParams == 2
    processTwoParamsCase(maskFunc, holderCalcParamRanges{1}, holderCalcParamRanges{2}, excludePoints, arity, customTitle, outputPrefix, precision, ...
        holderParamNames, latexHolderParamNames, useLaTeX, saveFigures, maskFuncName, yAxisLabel, isSaveAsGrayscale);
else
    processThreeParamsCase(maskFunc, holderCalcParamRanges{1}, holderCalcParamRanges{2}, holderCalcParamRanges{3}, excludePoints, arity, customTitle, outputPrefix, precision, ...
        holderParamNames, latexHolderParamNames, useLaTeX, saveFigures, maskFuncName, yAxisLabel, isSaveAsGrayscale);
end

% ===================== 子函数：无参数场景 =====================
    function processZeroParamCase(maskFunc, arity, precision, outputPrefix)
        % PROCESSZEROPARAMCASE 无参数场景下计算并打印Hölder正则性指数（仅计算+输出）
        waitbarHandle = waitbar(0, 'Starting calculation...', 'Name', 'Computing (Zero Param)...');
        waitbar(1, waitbarHandle, 'Computing progress: 100.0% (no parameter)');

        % 核心计算
        p = maskFunc();
        p = p(:);
        S = getS('a', p, 'M', arity);
        [holderLowerBound, holderInterval] = ssregularityPrecision(S, precision);
        intervalWidth = abs(holderInterval(2) - holderInterval(1));

        % 关闭进度条
        close(waitbarHandle);

        % 格式化输出
        fprintf('\n===================== 无参数场景 Hölder 计算结果 =====================\n');
        fprintf('1. 最小下界 (holderLowerBound)：%.8f\n', holderLowerBound);
        fprintf('2. Hölder 区间 (holderInterval)：[%.8f, %.8f]\n', holderInterval(1), holderInterval(2));
        fprintf('3. 区间宽度 (|上界-下界|)：%.8f\n', intervalWidth);
        fprintf('=====================================================================\n');

        % 可选保存数据
        if nargin >= 4 && ~isempty(outputPrefix)
            isInterpolated = false;
            saveData(1, [holderInterval(1), holderInterval(2)], isInterpolated, outputPrefix);
        end
    end

% ===================== 子函数：单参数场景 =====================
    function processOneParamCase(maskFunc, holderCalcRange, excludePoints, arity, titleStr, outputPrefix, precision, holderParamName, latexHolderParamName, useLaTeX, saveFigures, maskFuncName, yAxisLabel, isSaveAsGrayscale )
        % PROCESSONEPARAMCASE 单参数场景下计算并可视化Hölder指数

        % 初始化数据
        HolderMatrix = zeros(length(holderCalcRange), 2);
        HolderLowBound = zeros(length(holderCalcRange), 1);
        isInterpolated = false(length(holderCalcRange), 1);

        % 进度条
        waitbarHandle = waitbar(0, 'Starting calculation...', 'Name', 'Computing...');
        totalIterations = length(holderCalcRange);

        % 遍历计算每个参数点
        for i = 1:totalIterations
            param = holderCalcRange(i);
            waitbar(i/totalIterations, waitbarHandle, sprintf('Computing progress: %.1f%% (current value = %.6f)', 100*i/totalIterations, param));

            % 排除点处理
            if any(abs(param - excludePoints) < 1e-10)
                isInterpolated(i) = true;
                continue;
            end

            % 计算Hölder指数
            p = maskFunc(param);
            p = p(:);
            S = getS('a', p, 'M', arity);
            [holderLowerBound, holderInterval] = ssregularityPrecision(S, precision);

            % 存储结果
            HolderMatrix(i, 1) = holderInterval(1);
            HolderMatrix(i, 2) = holderInterval(2);
            HolderLowBound(i) = holderLowerBound;

            % 打印中间结果
            fprintf('Holder计算参数值 = %.6f, Hölder区间: [%.6f, %.6f]\n', param, holderInterval(1), holderInterval(2));
        end

        % 关闭进度条
        close(waitbarHandle);

        % 插值补全排除点
        HolderMatrix = interpolateExcludedPoints(holderCalcRange, HolderMatrix, isInterpolated);

        % 计算区间宽度
        differences = abs(HolderMatrix(:,2) - HolderMatrix(:,1));
        max_diff = max(differences(:));
        text_content = sprintf('Max(differences) = %.4f', max_diff);
        text_x = 0.95;
        text_y = 0.95;
        text_align = 'right';

        % 输出Top5最大宽度点
        [sortedDiffs, sortedIndices] = sort(differences, 'descend');
        numPoints = min(5, length(sortedDiffs));
        topIndices = sortedIndices(1:numPoints);
        fprintf('\nTop %d个最大区间宽度的参数点：\n', numPoints);
        for i = 1:numPoints
            idx = topIndices(i);
            fprintf('Holder计算参数值 = %.6f, 上界 = %.6f, 下界 = %.6f, 宽度 = %.6f\n', ...
                holderCalcRange(idx), HolderMatrix(idx,2), HolderMatrix(idx,1), differences(idx));
        end

        % 绘制区间边界图
        fig1 = figure('Name', 'Hölder Interval Bounds Plot');
        plot(holderCalcRange(~isInterpolated), HolderMatrix(~isInterpolated,1), 'o-', 'LineWidth', 2, 'Color', 'blue', 'DisplayName', '实际值（下界）');
        hold on;
        plot(holderCalcRange(~isInterpolated), HolderMatrix(~isInterpolated,2), 's-', 'LineWidth', 2, 'Color', 'green', 'DisplayName', '实际值（上界）');
        text(text_x, text_y, text_content, ...
            'Units', 'Normalized', 'HorizontalAlignment', text_align, ...
            'FontSize', 17, 'FontWeight', 'bold', 'Color', 'red', ...
            'BackgroundColor', [1,1,1,0.7]);

        % 插值点绘图
        if any(isInterpolated)
            plot(holderCalcRange(isInterpolated), HolderMatrix(isInterpolated,1), 'v--', 'LineWidth', 1, 'Color', 'red', 'DisplayName', '插值值（下界）');
            plot(holderCalcRange(isInterpolated), HolderMatrix(isInterpolated,2), '^--', 'LineWidth', 1, 'Color', 'magenta', 'DisplayName', '插值值（上界）');
        end

        % 坐标轴配置
        interpreter = 'latex';
        if ~useLaTeX
            interpreter = 'none';
        end
        xlabel(['$', latexHolderParamName, '$'], 'Interpreter', interpreter, 'FontSize', 12);
        ylabel(yAxisLabel, 'FontSize', 12);
        grid on;
        legend('show', 'Location', 'best');

        % 绘制下界图
        fig2 = figure('Name', 'Hölder Lower Bound Plot');
        plot(holderCalcRange, HolderLowBound, '-', 'LineWidth', 2, 'Color', 'blue', 'DisplayName', 'Hölder下界');
        xlabel(['$', latexHolderParamName, '$'], 'Interpreter', interpreter, 'FontSize', 12);
        ylabel(yAxisLabel, 'FontSize', 12);
        grid on;
        saveImageWithoutTitle(fig2, [outputPrefix, '_LowerBound'], {'emf', 'pdf'}, saveFigures, '下界图', isSaveAsGrayscale);
        title([titleStr, ' (下界)'], 'FontSize', 14, 'Interpreter', interpreter);

        % 打印最大值信息 + 保存数据
        printMaxValues(holderCalcRange, HolderMatrix, isInterpolated);
        saveData(holderCalcRange, HolderMatrix, isInterpolated, outputPrefix);
    end

% ===================== 子函数：双参数场景 =====================
    function processTwoParamsCase(maskFunc, holderCalcRange1, holderCalcRange2, excludePoints, arity, titleStr, outputPrefix, precision, holderParamNames, latexHolderParamNames, useLaTeX, saveFigures, maskFuncName, yAxisLabel, isSaveAsGrayscale )
        % PROCESSTWOPARAMSCASE 双参数场景下计算并可视化Hölder指数（曲线+3D曲面+等高线）

        % 参数名称适配
        holderParam1Name = holderParamNames{1};
        holderParam2Name = holderParamNames{2};
        latexHolderParam1Name = latexHolderParamNames{1};
        latexHolderParam2Name = latexHolderParamNames{2};
        interpreter = 'latex';
        if ~useLaTeX
            interpreter = 'none';
        end

        %% 场景1：固定第二个参数，绘制曲线对比图
        step2 = (holderCalcRange2(end) - holderCalcRange2(1)) / min(5, length(holderCalcRange2));
        selectedValues2 = holderCalcRange2(1):step2:holderCalcRange2(end);

        fig1 = figure('Name', [maskFuncName, ' 双参数Hölder指数曲线对比']);
        hold on;
        colors = get(gca, 'ColorOrder');
        legendEntries = cell(1, length(selectedValues2)*2);

        % 遍历固定参数值计算
        for j = 1:length(selectedValues2)
            param2 = selectedValues2(j);
            HolderLower = zeros(length(holderCalcRange1), 1);
            HolderUpper = zeros(length(holderCalcRange1), 1);

            waitbarHandle = waitbar(0, sprintf('%s = %.4f, 开始计算...', holderParam2Name, param2), 'Name', 'Calculating...');
            for i = 1:length(holderCalcRange1)
                param1 = holderCalcRange1(i);
                waitbar(i/length(holderCalcRange1), waitbarHandle);

                % 计算Hölder指数
                p = maskFunc(param1, param2);
                p = p(:);
                S = getS('a', p, 'M', arity);
                [~, holderInterval] = ssregularityPrecision(S, precision);

                HolderLower(i) = holderInterval(1);
                HolderUpper(i) = holderInterval(2);
                fprintf('%s = %.4f, %s = %.4f, Hölder区间: [%.6f, %.6f]\n', ...
                    holderParam1Name, param1, holderParam2Name, param2, holderInterval(1), holderInterval(2));
            end
            close(waitbarHandle);

            % 绘图
            colorIdx = mod(j-1, size(colors, 1)) + 1;
            currentColor = colors(colorIdx,:);
            plot(holderCalcRange1, HolderLower, '--', 'Color', currentColor, 'LineWidth', 1.5, ...
                'DisplayName', sprintf('下界（%s=%.2f）', holderParam2Name, param2));
            plot(holderCalcRange1, HolderUpper, '-', 'Color', currentColor, 'LineWidth', 1.5, ...
                'DisplayName', sprintf('上界（%s=%.2f）', holderParam2Name, param2));

            % 图例配置
            if useLaTeX
                legendEntries{2*j-1} = sprintf('下界（$%s=%.2f$）', latexHolderParam2Name, param2);
                legendEntries{2*j} = sprintf('上界（$%s=%.2f$）', latexHolderParam2Name, param2);
            else
                legendEntries{2*j-1} = sprintf('下界（%s=%.2f）', holderParam2Name, param2);
                legendEntries{2*j} = sprintf('上界（%s=%.2f）', holderParam2Name, param2);
            end
        end

        % 坐标轴配置
        xlabel(['$', latexHolderParam1Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
        ylabel(yAxisLabel, 'FontSize', 12);
        title([titleStr, sprintf(' (固定$%s$值)', latexHolderParam2Name)], 'FontSize', 14, 'Interpreter', interpreter);
        grid on;
        legend(legendEntries, 'Location', 'best', 'Interpreter', interpreter);
        hold off;

        %% 场景2：2D网格计算+3D曲面/等高线图
        fprintf('开始计算2D网格的Hölder指数...\n');
        totalPoints = length(holderCalcRange1) * length(holderCalcRange2);
        progress = 0;

        % 生成网格
        [X, Y] = meshgrid(holderCalcRange1, holderCalcRange2);
        HolderLowerMatrix = zeros(length(holderCalcRange2), length(holderCalcRange1));
        HolderUpperMatrix = zeros(length(holderCalcRange2), length(holderCalcRange1));

        % 进度条
        waitbarHandle = waitbar(0, 'Calculating 2D grid...', 'Name', 'Grid Calculation');

        % 遍历网格计算
        for j = 1:length(holderCalcRange2)
            param2 = holderCalcRange2(j);
            for i = 1:length(holderCalcRange1)
                param1 = holderCalcRange1(i);
                progress = progress + 1;
                waitbar(progress/totalPoints, waitbarHandle, ...
                    sprintf('进度: %.1f%% (%s = %.4f, %s = %.4f)', ...
                    100*progress/totalPoints, holderParam1Name, param1, holderParam2Name, param2));

                % 异常处理
                try
                    p = maskFunc(param1, param2);
                    p = p(:);
                    S = getS('a', p, 'M', arity);
                    [~, holderInterval] = ssregularityPrecision(S, precision);
                    HolderLowerMatrix(j, i) = holderInterval(1);
                    HolderUpperMatrix(j, i) = holderInterval(2);
                catch e
                    warning('计算失败（%s=%.4f, %s=%.4f）: %s', holderParam1Name, param1, holderParam2Name, param2, e.message);
                    HolderLowerMatrix(j, i) = NaN;
                    HolderUpperMatrix(j, i) = NaN;
                end
            end
        end
        close(waitbarHandle);

        % 计算区间宽度并输出Top5
        differences = abs(HolderUpperMatrix - HolderLowerMatrix);
        [sortedDiffs, sortedIndices] = sort(differences(:), 'descend');
        numPoints = min(5, length(sortedDiffs));
        topFlatIndices = sortedIndices(1:numPoints);
        [topRowIndices, topColIndices] = ind2sub(size(differences), topFlatIndices);

        fprintf('\nTop %d个最大区间宽度的参数点：\n', numPoints);
        for i = 1:numPoints
            param1 = holderCalcRange1(topColIndices(i));
            param2 = holderCalcRange2(topRowIndices(i));
            diff_val = differences(topFlatIndices(i));
            lower_val = HolderLowerMatrix(topRowIndices(i), topColIndices(i));
            upper_val = HolderUpperMatrix(topRowIndices(i), topColIndices(i));

            fprintf('%s = %.6f, %s = %.6f, 上界 = %.6f, 下界 = %.6f, 宽度 = %.6f\n', ...
                holderParam1Name, param1, holderParam2Name, param2, upper_val, lower_val, diff_val);
        end

        % 绘制3D曲面图（下界）
        fig2 = figure('Name', [maskFuncName, ' Hölder下界3D曲面']);
        surf(X, Y, HolderLowerMatrix);
        xlabel(['$', latexHolderParam1Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
        ylabel(['$', latexHolderParam2Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
        zlabel('Hölder指数下界', 'FontSize', 12);
        colorbar;
        shading interp;
        title([titleStr, ' (Hölder指数下界3D曲面)'], 'FontSize', 14, 'Interpreter', interpreter);

        % 绘制3D曲面图（上界）
        figure;
        surf(X, Y, HolderUpperMatrix);
        xlabel(['$', latexHolderParam1Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
        ylabel(['$', latexHolderParam2Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
        zlabel('Hölder指数上界', 'FontSize', 12);
        colorbar;
        shading interp;
        title([titleStr, ' (Hölder指数上界3D曲面)'], 'FontSize', 14, 'Interpreter', interpreter);

        % 绘制等高线图（下界）
        figure;
        contourf(X, Y, HolderLowerMatrix, 20);
        xlabel(['$', latexHolderParam1Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
        ylabel(['$', latexHolderParam2Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
        colorbar;
        saveFigure([outputPrefix, '_HolderLower_Contour'], {'emf', 'pdf'});
        title([titleStr, ' (Hölder指数下界等高线)'], 'FontSize', 14, 'Interpreter', interpreter);

        % 保存数据 + 输出最大值
        save([outputPrefix, '_HolderMatrix.mat'], 'X', 'Y', 'HolderLowerMatrix', 'HolderUpperMatrix');
        fprintf('矩阵数据已保存至：%s_HolderMatrix.mat\n', outputPrefix);

        [maxLowerVal, maxLowerIdx] = max(HolderLowerMatrix(:));
        [maxLowerRow, maxLowerCol] = ind2sub(size(HolderLowerMatrix), maxLowerIdx);
        maxParam1 = X(maxLowerRow, maxLowerCol);
        maxParam2 = Y(maxLowerRow, maxLowerCol);
        fprintf('最大Hölder下界：%.6f, 对应参数：%s = %.4f, %s = %.4f\n', ...
            maxLowerVal, holderParam1Name, maxParam1, holderParam2Name, maxParam2);
    end

% ===================== 子函数：三参数场景 =====================
    function processThreeParamsCase(maskFunc, holderCalcRange1, holderCalcRange2, holderCalcRange3, excludePoints, arity, titleStr, outputPrefix, precision, holderParamNames, latexHolderParamNames, useLaTeX, saveFigures, maskFuncName, yAxisLabel, isSaveAsGrayscale )
        % PROCESSTHREEPARAMSCASE 三参数场景下计算并可视化Hölder指数（3D散点+等值面+切片图）

        % 参数名称适配
        holderParam1Name = holderParamNames{1};
        holderParam2Name = holderParamNames{2};
        holderParam3Name = holderParamNames{3};
        latexHolderParam1Name = latexHolderParamNames{1};
        latexHolderParam2Name = latexHolderParamNames{2};
        latexHolderParam3Name = latexHolderParamNames{3};
        interpreter = 'latex';
        if ~useLaTeX
            interpreter = 'none';
        end

        %% 场景1：3D网格计算Hölder指数
        fprintf('开始计算3D网格的Hölder指数...\n');
        totalPoints = length(holderCalcRange1) * length(holderCalcRange2) * length(holderCalcRange3);
        progress = 0;

        % 数据存储
        HolderLower3D = zeros(length(holderCalcRange1), length(holderCalcRange2), length(holderCalcRange3));
        HolderUpper3D = zeros(length(holderCalcRange1), length(holderCalcRange2), length(holderCalcRange3));
        HolderDiff3D = zeros(length(holderCalcRange1), length(holderCalcRange2), length(holderCalcRange3));

        % 生成网格
        [X, Y, Z] = ndgrid(holderCalcRange1, holderCalcRange2, holderCalcRange3);
        X_flat = X(:);
        Y_flat = Y(:);
        Z_flat = Z(:);

        % 进度条
        waitbarHandle = waitbar(0, 'Calculating 3D grid...', 'Name', 'Grid Calculation');

        % 扁平化存储
        holderLower_flat = zeros(size(X_flat));
        holderUpper_flat = zeros(size(X_flat));
        holderDiff_flat = zeros(size(X_flat));

        % 遍历计算
        for idx = 1:length(X_flat)
            param1 = X_flat(idx);
            param2 = Y_flat(idx);
            param3 = Z_flat(idx);

            % 进度更新（每1%刷新一次）
            progress = progress + 1;
            if mod(progress, max(1, floor(totalPoints/100))) == 0
                waitbar(progress/totalPoints, waitbarHandle, ...
                    sprintf('进度: %.1f%% (%s = %.4f, %s = %.4f, %s = %.4f)', ...
                    100*progress/totalPoints, holderParam1Name, param1, holderParam2Name, param2, holderParam3Name, param3));
            end

            % 异常处理
            try
                p = maskFunc(param1, param2, param3);
                p = p(:);
                S = getS('a', p, 'M', arity);
                [~, holderInterval] = ssregularityPrecision(S, precision);

                holderLower_flat(idx) = holderInterval(1);
                holderUpper_flat(idx) = holderInterval(2);
                holderDiff_flat(idx) = abs(holderInterval(2) - holderInterval(1));

                % 映射回3D矩阵
                i = find(holderCalcRange1 == param1);
                j = find(holderCalcRange2 == param2);
                k = find(holderCalcRange3 == param3);
                HolderLower3D(i, j, k) = holderInterval(1);
                HolderUpper3D(i, j, k) = holderInterval(2);
                HolderDiff3D(i, j, k) = holderDiff_flat(idx);
            catch e
                holderLower_flat(idx) = NaN;
                holderUpper_flat(idx) = NaN;
                holderDiff_flat(idx) = NaN;
                warning('计算失败（%s=%.4f, %s=%.4f, %s=%.4f）: %s', ...
                    holderParam1Name, param1, holderParam2Name, param2, holderParam3Name, param3, e.message);
            end
        end
        close(waitbarHandle);

        % 输出Top5最大宽度点
        [sortedDiffs, sortedIndices] = sort(holderDiff_flat, 'descend');
        numPoints = min(5, length(sortedIndices));
        topIndices = sortedIndices(1:numPoints);

        fprintf('\nTop %d个最大区间宽度的参数点：\n', numPoints);
        for i = 1:numPoints
            idx = topIndices(i);
            param1 = X_flat(idx);
            param2 = Y_flat(idx);
            param3 = Z_flat(idx);
            fprintf('%s = %.6f, %s = %.6f, %s = %.6f, 上界 = %.6f, 下界 = %.6f, 宽度 = %.6f\n', ...
                holderParam1Name, param1, holderParam2Name, param2, holderParam3Name, param3, ...
                holderUpper_flat(idx), holderLower_flat(idx), holderDiff_flat(idx));
        end

        % 绘制3D散点图（下界）
        validIdx = ~isnan(holderLower_flat);
        fig1 = figure('Name', [maskFuncName, ' Hölder下界3D散点']);
        scatter3(X_flat(validIdx), Y_flat(validIdx), Z_flat(validIdx), 30, holderLower_flat(validIdx), 'filled');
        colormap('jet');
        colorbar;
        xlabel(['$', latexHolderParam1Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
        ylabel(['$', latexHolderParam2Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
        zlabel(['$', latexHolderParam3Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
        grid on;
        view(3);
        saveImageWithoutTitle(fig1, [outputPrefix, '_HolderLower_3D_Scatter'], {'emf', 'pdf'}, saveFigures, 'Hölder下界3D散点图', isSaveAsGrayscale);
        title([titleStr, ' (Hölder下界3D散点图)'], 'FontSize', 14, 'Interpreter', interpreter);

        % 绘制3D散点图（区间宽度）
        figure;
        scatter3(X_flat(validIdx), Y_flat(validIdx), Z_flat(validIdx), 30, holderDiff_flat(validIdx), 'filled');
        colormap('jet');
        colorbar;
        xlabel(['$', latexHolderParam1Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
        ylabel(['$', latexHolderParam2Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
        zlabel(['$', latexHolderParam3Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
        saveFigure([outputPrefix, '_HolderDiff_3D_Scatter'], {'emf', 'pdf'});
        title([titleStr, ' (Hölder区间宽度3D散点图)'], 'FontSize', 14, 'Interpreter', interpreter);
        grid on;
        view(3);

        % 输出最大值 + 保存数据
        [maxLower, maxLowerIdx] = max(holderLower_flat);
        fprintf('最大Hölder下界：%.6f, 对应参数：%s = %.4f, %s = %.4f, %s = %.4f\n', ...
            maxLower, holderParam1Name, X_flat(maxLowerIdx), holderParam2Name, Y_flat(maxLowerIdx), holderParam3Name, Z_flat(maxLowerIdx));

        save([outputPrefix, '_3D_HolderData.mat'], 'X_flat', 'Y_flat', 'Z_flat', ...
            'holderLower_flat', 'holderUpper_flat', 'holderDiff_flat', ...
            'HolderLower3D', 'HolderUpper3D', 'HolderDiff3D');
        fprintf('3D数据已保存至：%s_3D_HolderData.mat\n', outputPrefix);

        % 绘制等值面（下界高值区域）
        figure;
        holderThreshold = max(holderLower_flat) - (max(holderLower_flat) - min(holderLower_flat)) * 0.2;
        if sum(holderLower_flat >= holderThreshold) < 10
            holderThreshold = max(holderLower_flat) - (max(holderLower_flat) - min(holderLower_flat)) * 0.3;
        end

        try
            p = patch(isosurface(reshape(X_flat, size(HolderLower3D)), ...
                reshape(Y_flat, size(HolderLower3D)), ...
                reshape(Z_flat, size(HolderLower3D)), ...
                HolderLower3D, holderThreshold));
            p.FaceColor = 'red';
            p.EdgeColor = 'none';
            p.FaceAlpha = 0.7;
            xlabel(['$', latexHolderParam1Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
            ylabel(['$', latexHolderParam2Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
            zlabel(['$', latexHolderParam3Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
            view(3);
            grid on;
            daspect([1 1 1]);
            camlight;
            lighting gouraud;
            saveFigure([outputPrefix, '_HolderLower_Isosurface'], {'emf', 'pdf'});
            title([titleStr, sprintf(' (Hölder下界等值面 = %.4f)', holderThreshold)], 'FontSize', 14, 'Interpreter', interpreter);
        catch e
            warning('等值面绘制失败：%s', e.message);
        end
    end

% ===================== 辅助函数：插值补全排除点 =====================
    function result = interpolateExcludedPoints(holderCalcRange, holderMatrix, isInterpolated)
        % INTERPOLATEEXCLUDEDPOINTS 插值补全排除点的Hölder指数值
        result = holderMatrix;

        if any(isInterpolated)
            for i = 1:length(holderCalcRange)
                if isInterpolated(i)
                    % 查找左右有效邻点
                    leftIdx = find(~isInterpolated(1:i-1), 1, 'last');
                    rightIdx = find(~isInterpolated(i+1:end), 1, 'first') + i;

                    % 线性插值
                    if ~isempty(leftIdx) && ~isempty(rightIdx)
                        x = [holderCalcRange(leftIdx), holderCalcRange(rightIdx)];
                        y_lower = [holderMatrix(leftIdx,1), holderMatrix(rightIdx,1)];
                        result(i,1) = interp1(x, y_lower, holderCalcRange(i));
                        y_upper = [holderMatrix(leftIdx,2), holderMatrix(rightIdx,2)];
                        result(i,2) = interp1(x, y_upper, holderCalcRange(i));
                    elseif ~isempty(leftIdx)
                        result(i,1) = holderMatrix(leftIdx,1);
                        result(i,2) = holderMatrix(leftIdx,2);
                    elseif ~isempty(rightIdx)
                        result(i,1) = holderMatrix(rightIdx,1);
                        result(i,2) = holderMatrix(rightIdx,2);
                    end
                    fprintf('提示：已插值补全参数值 = %.5f 的缺失数据\n', holderCalcRange(i));
                end
            end
        end
    end

% ===================== 辅助函数：打印最大值信息 =====================
    function printMaxValues(holderCalcRange, holderMatrix, isInterpolated)
        % PRINTMAXVALUES 打印Hölder指数最大值及对应参数
        [maxHolderUpper, maxIndexUpper] = max(holderMatrix(:,2));
        maxParamUpper = holderCalcRange(maxIndexUpper);
        fprintf('最大Hölder上界：%f, 对应参数：%f\n', maxHolderUpper, maxParamUpper);
        if isInterpolated(maxIndexUpper)
            fprintf('注意：最大上界来自插值数据\n');
        end

        [maxHolderLower, maxIndexLower] = max(holderMatrix(:,1));
        maxParamLower = holderCalcRange(maxIndexLower);
        fprintf('最大Hölder下界：%f, 对应参数：%f\n', maxHolderLower, maxParamLower);
        if isInterpolated(maxIndexLower)
            fprintf('注意：最大下界来自插值数据\n');
        end
    end

% ===================== 辅助函数：保存数据 =====================
    function saveData(holderCalcRange, holderMatrix, isInterpolated, outputPrefix)
        % SAVEDATA 保存Hölder指数计算数据到MAT文件
        save([outputPrefix, '_Data.mat'], 'holderCalcRange', 'holderMatrix', 'isInterpolated');
        fprintf('数据已保存至：%s_Data.mat\n', outputPrefix);
    end

% ===================== 辅助函数：保存图片（基础版） =====================
    function saveFigure(filename, formats)
        % SAVEFIGURE 保存当前图片到指定格式
        for i = 1:length(formats)
            format = formats{i};
            exportgraphics(gcf, [filename, '.', format], 'ContentType', 'vector');
            fprintf('图片已保存为：%s.%s\n', filename, format);
        end
    end

% ===================== 辅助函数：保存无标题图片（支持灰度） =====================
    function saveImageWithoutTitle(fig, filename, formats, saveFigures, figTypeDesc, isSaveAsGrayscale)
        % SAVEIMAGEWITHOUTTITLE 保存无标题图片（支持灰度/彩色）
        if ~saveFigures
            fprintf('跳过图片保存：%s（用户禁用保存）\n', figTypeDesc);
            return;
        end

        % 隐藏标题
        titleObjs = findall(fig, 'Type', 'title');
        visibleStates = get(titleObjs, 'Visible');
        for i = 1:length(titleObjs)
            set(titleObjs(i), 'Visible', 'off');
        end
        drawnow;

        % 保存图片（适配灰度）
        try
            if isSaveAsGrayscale
                saveFigureWithGrayscale(fig, filename, formats, isSaveAsGrayscale, 'GrayValue', 0.3);
            else
                for i = 1:length(formats)
                    format = formats{i};
                    exportgraphics(fig, [filename, '.', format], 'ContentType', 'vector');
                end
                fprintf('无标题图片已保存：%s.%s\n', filename, strjoin(formats, ', '));
            end
        catch e
            warning('无标题图片保存失败：%s', e.message);
        end

        % 恢复标题
        if ~iscell(visibleStates) && length(titleObjs) == 1
            set(titleObjs, 'Visible', visibleStates);
        else
            for i = 1:length(titleObjs)
                set(titleObjs(i), 'Visible', visibleStates{i});
            end
        end
        drawnow;
    end

% ===================== 辅助函数：参数名转LaTeX格式 =====================
    function latexStr = toLatex(holderParamName)
        % TOLATEX 将参数名转换为LaTeX格式（适配希腊字母/下标）
        greekLetters = struct(...
            'alpha', '\alpha', 'beta', '\beta', 'gamma', '\gamma', 'delta', '\delta', ...
            'epsilon', '\epsilon', 'varepsilon', '\varepsilon', 'zeta', '\zeta', 'eta', '\eta', ...
            'theta', '\theta', 'vartheta', '\vartheta', 'iota', '\iota', 'kappa', '\kappa', ...
            'lambda', '\lambda', 'mu', '\mu', 'nu', '\nu', 'xi', '\xi', 'pi', '\pi', ...
            'varpi', '\varpi', 'rho', '\rho', 'varrho', '\varrho', 'sigma', '\sigma', ...
            'varsigma', '\varsigma', 'tau', '\tau', 'upsilon', '\upsilon', 'phi', '\phi', ...
            'varphi', '\varphi', 'chi', '\chi', 'psi', '\psi', 'omega', '\omega', ...
            'Gamma', '\Gamma', 'Delta', '\Delta', 'Theta', '\Theta', 'Lambda', '\Lambda', ...
            'Xi', '\Xi', 'Pi', '\Pi', 'Sigma', '\Sigma', 'Upsilon', '\Upsilon', ...
            'Phi', '\Phi', 'Psi', '\Psi', 'Omega', '\Omega');

        % 希腊字母转换
        if isfield(greekLetters, holderParamName)
            latexStr = greekLetters.(holderParamName);
        else
            % 下标处理（如 omega_1 → \omega_{1}）
            if contains(holderParamName, '_')
                parts = strsplit(holderParamName, '_');
                if isfield(greekLetters, parts{1})
                    firstPart = greekLetters.(parts{1});
                else
                    firstPart = parts{1};
                end
                latexStr = [firstPart, '_{', parts{2}, '}'];
            else
                % 隐式下标（如 omega1 → \omega_{1}）
                matches = regexp(holderParamName, '([a-zA-Z]+)(\d+)', 'tokens');
                if ~isempty(matches) && length(matches{1}) == 2
                    base = matches{1}{1};
                    subscript = matches{1}{2};
                    if isfield(greekLetters, base)
                        latexStr = [greekLetters.(base), '_{', subscript, '}'];
                    else
                        latexStr = [base, '_{', subscript, '}'];
                    end
                else
                    latexStr = holderParamName;
                end
            end
        end
    end

% ===================== 辅助函数：绘制Top宽度柱状图 =====================
    function plotTopDifferences(xValues, differences, titleStr, outputPrefix, holderParamName, latexHolderParamName, useLaTeX, saveFigures)
        % PLOTTOPDIFFERENCES 绘制Top N区间宽度柱状图
        fig = figure('Name', 'Top Interval Widths Bar Chart');

        % 适配x轴类型（数值/字符串）
        if iscell(xValues)
            bar(differences);
            set(gca, 'XTick', 1:length(xValues), 'XTickLabel', xValues);
            xtickangle(45);
        else
            bar(1:length(differences), differences);
            set(gca, 'XTick', 1:length(differences));
            xticklabels(arrayfun(@(x) sprintf('%.3f', x), xValues, 'UniformOutput', false));
        end

        % 配置标签
        title([titleStr, ' - Top区间宽度'], 'FontSize', 14);
        ylabel('区间宽度', 'FontSize', 12);
        if ~isempty(holderParamName)
            interpreter = 'latex';
            if ~useLaTeX
                interpreter = 'none';
            end
            xlabel(['$', latexHolderParamName, '$'], 'Interpreter', interpreter, 'FontSize', 12);
        else
            xlabel('参数位置', 'FontSize', 12);
        end

        % 网格 + 数值标注
        grid on;
        for i = 1:length(differences)
            text(i, differences(i) + max(differences)*0.02, sprintf('%.4f', differences(i)), ...
                'HorizontalAlignment', 'center', 'FontSize', 10);
        end

        % 保存图片
        if saveFigures
            saveImageWithoutTitle(fig, [outputPrefix, '_TopDifferences'], {'emf', 'pdf'}, saveFigures, 'Top区间宽度柱状图');
        end
    end
end

%% function plotHolderExponents(maskFunction, paramRanges, varargin)
% % plotHolderExponents Render Holder exponent plots for subdivision schemes
% %
% % Input arguments:
% %   maskFunction - Function handle pointing to specific mask @maskSixPointsArity6Zhong
% %   paramRanges  - Cell array containing parameter ranges, e.g. {-3:0.05:3} or {-3:0.05:3, 0:0.1:1}
% %
% % Optional arguments (name-value pairs):
% %   'Arity'      - Subdivision arity, default value is 6
% %   'ExcludePoints' - Points to exclude, default is empty
% %   'Title'      - Chart title, automatically generated based on mask name by default
% %   'OutputPrefix' - Output file prefix, automatically generated based on mask name by default
% %   'Precision'  - Calculation precision, default value is 1e-12
% %   'ParamNames' - Parameter name cell array, e.g. {'alpha', 'beta'} or {'w', 'mu', 'lambda'}
% %   'UseLaTeX'   - Whether to use LaTeX rendering for parameter names, default is true
% %   'SaveFigures' - Whether to save figures, default is true
% %
% % Examples:
% %   renderHolderExponents(@maskSixPointsArity6Zhong, {-3:0.05:3})
% %   renderHolderExponents(@someOtherMask, {0:0.1:1, -2:0.2:2}, 'Arity', 4, 'ParamNames', {'w', 'mu'}, 'SaveFigures', false)
%
% % Parse input arguments
% p = inputParser;
% p.addRequired('maskFunction', @(x) isa(x, 'function_handle'));
% p.addRequired('paramRanges', @iscell);
% p.addParameter('Arity', 6, @isnumeric);
% p.addParameter('ExcludePoints', [], @isnumeric);
% p.addParameter('Title', '', @ischar);
% p.addParameter('OutputPrefix', '', @ischar);
% p.addParameter('Precision', 1e-12, @isnumeric);
% p.addParameter('ParamNames', {}, @iscell);
% % Add a new optional parameter for y-axis label
% p.addParameter('yAxisLabel','',@ischar)
% p.addParameter('UseLaTeX', true, @islogical);
% p.addParameter('SaveFigures', true, @islogical); % New parameter for whether to save figures
% p.addParameter('isSaveAsGrayscale', false, @islogical);
% p.parse(maskFunction, paramRanges, varargin{:});
%
% % Get parameters
% maskFunc = p.Results.maskFunction;
% paramRanges = p.Results.paramRanges;
% arity = p.Results.Arity;
% excludePoints = p.Results.ExcludePoints;
% customTitle = p.Results.Title;
% outputPrefix = p.Results.OutputPrefix;
% precision = p.Results.Precision;
% paramNames = p.Results.ParamNames;
% useLaTeX = p.Results.UseLaTeX;
% saveFigures = p.Results.SaveFigures; % Get whether to save figures
% yAxisLabel = p.Results.yAxisLabel;
% isSaveAsGrayscale = p.Results.isSaveAsGrayscale; % Get grayscale saving option
%
%
% % Ensure sufficient parameter names
% if iscell(paramRanges)
%     % 若为cell数组：统计其中“非空的有效参数范围”数量
%     numParams = 0;
%     for i = 1:length(paramRanges)
%         % 仅当cell元素非空时，计为有效参数
%         if ~isempty(paramRanges{i})
%             numParams = numParams + 1;
%         end
%     end
% else
%     % 若为普通数组：直接判断是否为空
%     if isempty(paramRanges)
%         numParams = 0;
%     else
%         numParams = length(paramRanges);
%     end
% end
% if isempty(paramNames)
%     paramNames = cell(1, numParams);
%     for i = 1:numParams
%         paramNames{i} = sprintf('Param%d', i);
%     end
% elseif length(paramNames) < numParams
%     for i = length(paramNames)+1:numParams
%         paramNames{i} = sprintf('Param%d', i);
%     end
% end
%
% % Convert parameter names if using LaTeX
% if useLaTeX
%     latexParamNames = cell(size(paramNames));
%     for i = 1:length(paramNames)
%         latexParamNames{i} = toLatex(paramNames{i});
%     end
% else
%     latexParamNames = paramNames;
% end
%
%
% % Close all previously opened waitbars
% delete(findall(0,'type','figure','tag','TMWWaitbar'));
%
% % Get mask name and default title and output filename
% [~, maskFuncName] = fileparts(func2str(maskFunc));
% if isempty(customTitle)
%     %customTitle = sprintf('%s Subdivision Function Hölder Exponent Plot', maskFuncName);
%     customTitle = sprintf('Subdivision Function Hölder Exponent Plot');
% end
%
% % Determine output prefix, including mask name
% if isempty(outputPrefix)
%     outputPrefix = sprintf('HolderExponent_%s', maskFuncName);
% else
%     % Add mask name to prefix if missing
%     if ~contains(outputPrefix, maskFuncName)
%         outputPrefix = [outputPrefix, '_', maskFuncName];
%     end
% end
%
% % Parameter count validation
% if numParams > 3
%     error('Currently does not support more than 3 parameters');
% end
%
% % Handle different cases based on parameter count
% % Handle different cases based on parameter count
% if numParams == 0
%     % Zero parameter case (no input parameters, single calculation)
%     processZeroParamCase(maskFunc, arity, precision, outputPrefix);
% elseif numParams == 1
%     % Single parameter case
%     processOneParamCase(maskFunc, paramRanges{1}, excludePoints, arity, customTitle, outputPrefix, precision, paramNames{1}, latexParamNames{1}, useLaTeX, saveFigures, maskFuncName, yAxisLabel, isSaveAsGrayscale);
% elseif numParams == 2
%     % Two parameter case
%     processTwoParamsCase(maskFunc, paramRanges{1}, paramRanges{2}, excludePoints, arity, customTitle, outputPrefix, precision, paramNames, latexParamNames, useLaTeX, saveFigures, maskFuncName, yAxisLabel, isSaveAsGrayscale);
% else
%     % Three parameter case
%     processThreeParamsCase(maskFunc, paramRanges{1}, paramRanges{2}, paramRanges{3}, excludePoints, arity, customTitle, outputPrefix, precision, paramNames, latexParamNames, useLaTeX, saveFigures, maskFuncName, yAxisLabel, isSaveAsGrayscale);
% end
% end
% function processZeroParamCase(maskFunc, arity, precision, outputPrefix)
% % PROCESSZEROPARAMCASE 无参数场景下计算并打印Hölder正则性指数（仅计算+输出）
% % 输入参数：
% %   maskFunc       - 无参掩码函数（调用方式：maskFunc()）
% %   arity          - 掩码的元数（传递给getS函数）
% %   precision      - 正则性计算精度（传递给ssregularityPrecision）
% %   outputPrefix   - 结果保存前缀（若需保存数据，可保留；仅打印时可忽略）
%
% % ===================== 初始化进度条（简化）=====================
% waitbarHandle = waitbar(0, 'Starting calculation...', 'Name', 'Computing (Zero Param)...');
% waitbar(1, waitbarHandle, 'Computing progress: 100.0% (no parameter)');
%
% % ===================== 核心计算逻辑 =====================
% % 无参调用掩码函数
% p = maskFunc();
% p = p(:);  % 转为列向量（与原逻辑保持一致，兼容getS输入要求）
%
% % 调用getS函数（需确保该函数已定义）
% S = getS('a', p, 'M', arity);
%
% % 计算Hölder正则性指数（核心结果）
% [holderLowerBound, holderInterval] = ssregularityPrecision(S, precision);
%
% % 计算区间宽度（上界-下界，取绝对值确保非负）
% intervalWidth = abs(holderInterval(2) - holderInterval(1));
%
% % ===================== 关闭进度条 =====================
% close(waitbarHandle);
%
% % ===================== 格式化打印结果 =====================
% fprintf('\n===================== 无参数场景 Hölder 计算结果 =====================\n');
% fprintf('1. 最小下界 (holderLowerBound)：%.8f\n', holderLowerBound);
% fprintf('2. Hölder 区间 (holderInterval)：[%.8f, %.8f]\n', holderInterval(1), holderInterval(2));
% fprintf('3. 区间宽度 (|上界-下界|)：%.8f\n', intervalWidth);
% fprintf('=====================================================================\n');
%
% % （可选）若需保存数据，保留原saveData逻辑（无参数时用占位值1代替range）
% if nargin >= 4 && ~isempty(outputPrefix)
%     isInterpolated = false;  % 无参数无插值
%     saveData(1, [holderInterval(1), holderInterval(2)], isInterpolated, outputPrefix);
% end
% end
%
% function processOneParamCase(maskFunc, range, excludePoints, arity, titleStr, outputPrefix, precision, paramName, latexParamName, useLaTeX, saveFigures, maskFuncName,yAxisLabel,isSaveAsGrayscale )
% % Process single parameter case
%
% % Initialize data
% HolderMatrix = zeros(length(range), 2);
% HolderLowBound = zeros(length(range), 1);
% isInterpolated = false(length(range), 1);
%
% % Create progress bar
% waitbarHandle = waitbar(0, 'Starting calculation...', 'Name', 'Computing...');
% totalIterations = length(range);
%
% % Loop through each point to calculate Hölder exponent
% for i = 1:totalIterations
%     % Update progress bar
%     param = range(i);
%     waitbar(i/totalIterations, waitbarHandle, sprintf('Computing progress: %.1f%% (current value = %.6f)', 100*i/totalIterations, param));
%
%     % Check if it's an excluded point
%     if any(abs(param - excludePoints) < 1e-10)
%         isInterpolated(i) = true;
%         continue;
%     end
%
%     % Calculate the mask Hölder exponent
%     p = maskFunc(param);
%     p = p(:);
%     S = getS('a', p, 'M', arity);
%
%     [holderLowerBound, holderInterval] = ssregularityPrecision(S, precision);
%
%     % Store results
%     HolderMatrix(i, 1) = holderInterval(1); % Lower bound
%     HolderMatrix(i, 2) = holderInterval(2); % Upper bound
%     HolderLowBound(i) = holderLowerBound;   % Minimum lower bound
%
%     % Display results
%     fprintf('Parameter value = %.6f, Hölder interval: [%.6f, %.6f]\n', param, holderInterval(1), holderInterval(2));
% end
%
% % Close progress bar
% close(waitbarHandle);
%
% % Interpolate excluded points
% HolderMatrix = interpolateExcludedPoints(range, HolderMatrix, isInterpolated);
%
% % Calculate interval width
% differences = abs(HolderMatrix(:,2) - HolderMatrix(:,1));
% max_diff = max(differences(:));
% text_content = sprintf('Max(differences) = %.4f', max_diff);
% text_x = 0.95;  % x轴95%位置（靠右）
% text_y = 0.95;  % y轴95%位置（靠上）
% text_align = 'right';  % 文字右对齐，避免超出图边界
%
% % Find top 5 points with largest interval width
% [sortedDiffs, sortedIndices] = sort(differences, 'descend');
% numPoints = min(5, length(sortedDiffs));
% topIndices = sortedIndices(1:numPoints);
%
% % Output top 5 points with largest interval width
% fprintf('\nTop %d points with largest interval width:\n', numPoints);
% for i = 1:numPoints
%     idx = topIndices(i);
%     fprintf('Parameter value = %.6f, Upper bound = %.6f, Lower bound = %.6f, Width = %.6f\n', ...
%         range(idx), HolderMatrix(idx,2), HolderMatrix(idx,1), differences(idx));
% end
%
% % Plot bar chart of top 5 points with largest interval width
% % plotTopDifferences(range(topIndices), differences(topIndices), ...
% %     titleStr, outputPrefix, paramName, latexParamName, useLaTeX, saveFigures);
%
% % Plot interval bounds graph
% fig1 = figure('Name', [ ' Hölder Interval Bounds Plot']);  % Set figure name for identification
% plot(range(~isInterpolated), HolderMatrix(~isInterpolated,1), 'o-', 'LineWidth', 2, 'Color', 'blue', 'DisplayName', 'Actual values (lower bound)');
% hold on;
% plot(range(~isInterpolated), HolderMatrix(~isInterpolated,2), 's-', 'LineWidth', 2, 'Color', 'green', 'DisplayName', 'Actual values (upper bound)');
% text(text_x, text_y, text_content, ...
%     'Units', 'Normalized', ...  %用相对坐标，适配所有图
%     'HorizontalAlignment', text_align, ...  %文字对齐方式
%     'FontSize', 17, ...  % 字体大小（按需调整）
%     'FontWeight', 'bold', ...  % 加粗，突出显示
%     'Color', 'red', ...  %
%     'BackgroundColor', [1,1,1,0.7]);  %白色半透明背景，避免遮挡曲线
%
% % （原代码后续逻辑保留，如 legend、xlabel、ylabel 等）
% legend('Location', 'best');  % 图例自动选最佳位置
%
%
% if any(isInterpolated)
%     plot(range(isInterpolated), HolderMatrix(isInterpolated,1), 'v--', 'LineWidth', 1, 'Color', 'red', 'DisplayName', 'Interpolated (lower bound)');
%     plot(range(isInterpolated), HolderMatrix(isInterpolated,2), '^--', 'LineWidth', 1, 'Color', 'magenta', 'DisplayName', 'Interpolated (upper bound)');
% end
%
% interpreter = 'latex';
% if ~useLaTeX
%     interpreter = 'none';
% end
%
% xlabel(['$', latexParamName, '$'], 'Interpreter', interpreter, 'FontSize', 12);
% ylabel(yAxisLabel, 'FontSize', 12);
%
% grid on;
% legend('show', 'Location', 'best');
%
% % Save interval plot
% %saveImageWithoutTitle(fig1, [outputPrefix, '_Interval'], {'emf', 'pdf'}, saveFigures, 'Interval bounds plot');
% %title(titleStr, 'FontSize', 14, 'Interpreter', interpreter);
%
% % Create lower bound plot
% fig2 = figure('Name', [' Hölder Lower Bound Plot']);  % Set figure name for identification
% plot(range, HolderLowBound, '-', 'LineWidth', 2, 'Color', 'blue', 'DisplayName', 'Hölder Lower Bound');
%
% xlabel(['$', latexParamName, '$'], 'Interpreter', interpreter, 'FontSize', 12);
% ylabel(yAxisLabel, 'FontSize', 12);
%
% grid on;
%
% saveImageWithoutTitle(fig2, [outputPrefix, '_LowerBound'], {'emf', 'pdf'}, saveFigures, 'Lower bound plot', isSaveAsGrayscale);
% title([titleStr, ' (Lower Bound)'], 'FontSize', 14, 'Interpreter', interpreter);
%
% printMaxValues(range, HolderMatrix, isInterpolated);
%
%
% saveData(range, HolderMatrix, isInterpolated, outputPrefix);
% end
%
% function processTwoParamsCase(maskFunc, range1, range2, excludePoints, arity, titleStr, outputPrefix, precision, paramNames, latexParamNames, useLaTeX, saveFigures, maskFuncName,yAxisLabel,isSaveAsGrayscale )
% % Process two parameters case
% % 1. Generate curve comparison plots with fixed second parameter
% % 2. Generate 3D surface and contour plots of Hölder exponents
%
% % Parameter names
% param1Name = paramNames{1};
% param2Name = paramNames{2};
%
% % LaTeX names
% latexParam1Name = latexParamNames{1};
% latexParam2Name = latexParamNames{2};
%
% % Interpreter
% interpreter = 'latex';
% if ~useLaTeX
%     interpreter = 'none';
% end
%
% %% Case 1: Select fixed values of the second parameter for curve plotting
% step2 = (range2(end) - range2(1)) / min(5, length(range2));
% selectedValues2 = range2(1):step2:range2(end);
%
% % Create multi-parameter Hölder exponent curve plot
% fig1 = figure('Name', [maskFuncName, ' Multi-Parameter Hölder Exponent Curve Plot']);  % Set figure name for identification
% hold on;
%
% % Get color palette
% colors = get(gca, 'ColorOrder');
%
% % Initialize legend entries
% legendEntries = cell(1, length(selectedValues2)*2);
%
% for j = 1:length(selectedValues2)
%     param2 = selectedValues2(j);
%
%     % Initialize Hölder exponent array for current parameter
%     HolderLower = zeros(length(range1), 1);
%     HolderUpper = zeros(length(range1), 1);
%
%     % Create waitbar
%     waitbarHandle = waitbar(0, sprintf('%s = %.4f, Starting calculation...', param2Name, param2), 'Name', 'Calculating...');
%
%     for i = 1:length(range1)
%         param1 = range1(i);
%         waitbar(i/length(range1), waitbarHandle);
%
%         % Calculate Hölder exponent
%         p = maskFunc(param1, param2);
%         p = p(:);
%         S = getS('a', p, 'M', arity);
%
%         [~, holderInterval] = ssregularityPrecision(S, precision);
%
%         HolderLower(i) = holderInterval(1);
%         HolderUpper(i) = holderInterval(2);
%
%         fprintf('%s = %.4f, %s = %.4f, Hölder interval: [%.6f, %.6f]\n', ...
%             param1Name, param1, param2Name, param2, holderInterval(1), holderInterval(2));
%     end
%
%     close(waitbarHandle);
%
%     % Get current plot color
%     colorIdx = mod(j-1, size(colors, 1)) + 1;
%     currentColor = colors(colorIdx,:);
%
%     % Plot Hölder bounds
%
%     plot(range1, HolderLower, '--', 'Color', currentColor, 'LineWidth', 1.5, ...
%         'DisplayName', sprintf('Lower Bound (%s=%.2f)', param2Name, param2));
%
%     plot(range1, HolderUpper, '-', 'Color', currentColor, 'LineWidth', 1.5, ...
%         'DisplayName', sprintf('Upper Bound (%s=%.2f)', param2Name, param2));
%
%     % Set legend entries
%     if useLaTeX
%         legendEntries{2*j-1} = sprintf('Lower Bound ($%s=%.2f$)', latexParam2Name, param2);
%         legendEntries{2*j} = sprintf('Upper Bound ($%s=%.2f$)', latexParam2Name, param2);
%     else
%         legendEntries{2*j-1} = sprintf('Lower Bound (%s=%.2f)', param2Name, param2);
%         legendEntries{2*j} = sprintf('Upper Bound (%s=%.2f)', param2Name, param2);
%     end
% end
%
% % Set axis labels
% xlabel(['$', latexParam1Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
% ylabel(yAxisLabel, 'FontSize', 12);
% if useLaTeX
%     title([titleStr, sprintf(' (Fixed $%s$ Values)', latexParam2Name)], 'FontSize', 14, 'Interpreter', interpreter);
% else
%     title([titleStr, sprintf(' (Fixed %s Values)', param2Name)], 'FontSize', 14, 'Interpreter', interpreter);
% end
% grid on;
% legend(legendEntries, 'Location', 'best', 'Interpreter', interpreter);
% hold off
%
% % Save curve plot
% % saveImageWithoutTitle(fig1, [outputPrefix, '_MultiParam2_Lines'], {'emf', 'pdf'}, saveFigures, 'Multi-parameter curve plot');
%
% %% Case 2: Calculate and plot 3D surface & contour plots of Hölder exponents
%
% % Calculation prompt
% fprintf('Starting calculation of Hölder exponents for 2D grid...\n');
% totalPoints = length(range1) * length(range2);
% progress = 0;
%
% % Generate grid
% [X, Y] = meshgrid(range1, range2);
% HolderLowerMatrix = zeros(length(range2), length(range1));
% HolderUpperMatrix = zeros(length(range2), length(range1));
%
% % Create progress bar
% waitbarHandle = waitbar(0, 'Calculating 2D grid...', 'Name', 'Grid Calculation');
%
% % Calculate Hölder exponent for each grid point
% for j = 1:length(range2)
%     param2 = range2(j);
%
%     for i = 1:length(range1)
%         param1 = range1(i);
%
%         % Update progress
%         progress = progress + 1;
%         waitbar(progress/totalPoints, waitbarHandle, ...
%             sprintf('Progress: %.1f%% (%s = %.4f, %s = %.4f)', ...
%             100*progress/totalPoints, param1Name, param1, param2Name, param2));
%
%         % Calculate mask Hölder exponent (with error handling)
%         try
%             p = maskFunc(param1, param2);
%             p = p(:);
%             S = getS('a', p, 'M', arity);
%
%             [~, holderInterval] = ssregularityPrecision(S, precision);
%
%             HolderLowerMatrix(j, i) = holderInterval(1);
%             HolderUpperMatrix(j, i) = holderInterval(2);
%         catch e
%             % Record as NaN if calculation fails
%             warning('Calculation failed for %s = %.4f, %s = %.4f: %s', ...
%                 param1Name, param1, param2Name, param2, e.message);
%             HolderLowerMatrix(j, i) = NaN;
%             HolderUpperMatrix(j, i) = NaN;
%         end
%     end
% end
%
% % Close progress bar
% close(waitbarHandle);
%
% % Calculate interval width
% differences = abs(HolderUpperMatrix - HolderLowerMatrix);
%
% % Find top 5 points with largest interval width
% [sortedDiffs, sortedIndices] = sort(differences(:), 'descend');
% numPoints = min(5, length(sortedDiffs));
% topFlatIndices = sortedIndices(1:numPoints);
%
% % Convert to 2D indices
% [topRowIndices, topColIndices] = ind2sub(size(differences), topFlatIndices);
%
% % Initialize parameter values and widths
% paramValues = cell(numPoints, 1);
% diffValues = zeros(numPoints, 1);
%
% % Output top 5 points with largest interval width
% fprintf('\nTop %d points with largest interval width:\n', numPoints);
% for i = 1:numPoints
%     param1 = range1(topColIndices(i));
%     param2 = range2(topRowIndices(i));
%     diff_val = differences(topFlatIndices(i));
%     lower_val = HolderLowerMatrix(topRowIndices(i), topColIndices(i));
%     upper_val = HolderUpperMatrix(topRowIndices(i), topColIndices(i));
%
%     fprintf('%s = %.6f, %s = %.6f, Upper Bound = %.6f, Lower Bound = %.6f, Width = %.6f\n', ...
%         paramNames{1}, param1, paramNames{2}, param2, upper_val, lower_val, diff_val);
%
%     paramValues{i} = sprintf('(%s=%.2f,%s=%.2f)', paramNames{1}, param1, paramNames{2}, param2);
%     diffValues(i) = diff_val;
% end
%
% % Plot bar chart of top 5 points with largest interval width
% % plotTopDifferences(paramValues, diffValues, titleStr, outputPrefix, '', '', useLaTeX, saveFigures);
%
% % Plot Hölder lower bound 3D surface
% fig2 = figure('Name', [maskFuncName, ' Hölder Lower Bound 3D Surface']);  % Set figure name for identification
% surf(X, Y, HolderLowerMatrix);
% xlabel(['$', latexParam1Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
% ylabel(['$', latexParam2Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
% zlabel('Hölder Exponent Lower Bound', 'FontSize', 12);
% colorbar;
% shading interp;
% % Save 3D surface plot
% % saveImageWithoutTitle(fig2, [outputPrefix, '_HolderLower_3D'], {'emf', 'pdf'}, saveFigures, 'Lower bound 3D surface plot');
% title([titleStr, ' (Hölder Exponent Lower Bound 3D Surface)'], 'FontSize', 14, 'Interpreter', interpreter);
%
% % Plot Hölder upper bound 3D surface
% figure;
% surf(X, Y, HolderUpperMatrix);
% xlabel(['$', latexParam1Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
% ylabel(['$', latexParam2Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
% zlabel('Hölder Exponent Upper Bound', 'FontSize', 12);
%
% colorbar;
% shading interp;
% % Save 3D surface plot
% % saveFigure([outputPrefix, '_HolderUpper_3D'], {'emf', 'pdf'});
% title([titleStr, ' (Hölder Exponent Upper Bound 3D Surface)'], 'FontSize', 14, 'Interpreter', interpreter);
%
% % Plot Hölder lower bound contour plot
% figure;
% contourf(X, Y, HolderLowerMatrix, 20);
% xlabel(['$', latexParam1Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
% ylabel(['$', latexParam2Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
% colorbar;
% % Save contour plot
% saveFigure([outputPrefix, '_HolderLower_Contour'], {'emf', 'pdf'});
% title([titleStr, ' (Hölder Exponent Lower Bound Contour)'], 'FontSize', 14, 'Interpreter', interpreter);
%
% % Save matrix data
% save([outputPrefix, '_HolderMatrix.mat'], 'X', 'Y', 'HolderLowerMatrix', 'HolderUpperMatrix');
% fprintf('Matrix data saved to file: %s_HolderMatrix.mat\n', outputPrefix);
%
% % Find maximum lower bound value
% [maxLowerVal, maxLowerIdx] = max(HolderLowerMatrix(:));
% [maxLowerRow, maxLowerCol] = ind2sub(size(HolderLowerMatrix), maxLowerIdx);
% maxParam1 = X(maxLowerRow, maxLowerCol);
% maxParam2 = Y(maxLowerRow, maxLowerCol);
%
% fprintf('Maximum Hölder Lower Bound: %.6f, Corresponding Parameters: %s = %.4f, %s = %.4f\n', ...
%     maxLowerVal, param1Name, maxParam1, param2Name, maxParam2);
% end
%
% function processThreeParamsCase(maskFunc, range1, range2, range3, excludePoints, arity, titleStr, outputPrefix, precision, paramNames, latexParamNames, useLaTeX, saveFigures, maskFuncName,yAxisLabel,isSaveAsGrayscale )
% % Process three parameters case
% % 1. Calculate and plot 3D scatter & isosurface for grid data
% % 2. Plot 2D slice plots with fixed third parameter
% % 3. Plot 1D curve comparison with fixed second & third parameters
%
% % Parameter names
% param1Name = paramNames{1};
% param2Name = paramNames{2};
% param3Name = paramNames{3};
%
% % LaTeX parameter names
% latexParam1Name = latexParamNames{1};
% latexParam2Name = latexParamNames{2};
% latexParam3Name = latexParamNames{3};
%
% % Interpreter selection
% interpreter = 'latex';
% if ~useLaTeX
%     interpreter = 'none';
% end
%
% %% Case 1: Calculate and plot 3D scatter & isosurface for 3-parameter grid
%
% % First, calculate Hölder exponents for 3D grid
% fprintf('Starting calculation of Hölder exponents for 3D grid...\n');
% totalPoints = length(range1) * length(range2) * length(range3);
% progress = 0;
%
% % Data storage
% HolderLower3D = zeros(length(range1), length(range2), length(range3));
% HolderUpper3D = zeros(length(range1), length(range2), length(range3));
% HolderDiff3D = zeros(length(range1), length(range2), length(range3));
%
% % Generate grid
% [X, Y, Z] = ndgrid(range1, range2, range3);
% X_flat = X(:);
% Y_flat = Y(:);
% Z_flat = Z(:);
%
% % Create progress bar
% waitbarHandle = waitbar(0, 'Calculating 3D grid...', 'Name', 'Grid Calculation');
%
% % Initialize flat storage arrays
% holderLower_flat = zeros(size(X_flat));
% holderUpper_flat = zeros(size(X_flat));
% holderDiff_flat = zeros(size(X_flat));
%
% % Calculate Hölder exponent for each grid point
% for idx = 1:length(X_flat)
%     param1 = X_flat(idx);
%     param2 = Y_flat(idx);
%     param3 = Z_flat(idx);
%
%     % Update progress (update every 1% to avoid frequent refreshes)
%     progress = progress + 1;
%     if mod(progress, max(1, floor(totalPoints/100))) == 0
%         waitbar(progress/totalPoints, waitbarHandle, ...
%             sprintf('Progress: %.1f%% (%s = %.4f, %s = %.4f, %s = %.4f)', ...
%             100*progress/totalPoints, param1Name, param1, param2Name, param2, param3Name, param3));
%     end
%
%     % Calculate mask Hölder exponent (with error handling)
%     try
%         p = maskFunc(param1, param2, param3);
%         p = p(:);
%         S = getS('a', p, 'M', arity);
%
%         [~, holderInterval] = ssregularityPrecision(S, precision);
%
%         % Store in flat arrays
%         holderLower_flat(idx) = holderInterval(1);
%         holderUpper_flat(idx) = holderInterval(2);
%         holderDiff_flat(idx) = holderInterval(2) - holderInterval(1);
%
%         % Map back to 3D matrix
%         i = find(range1 == param1);
%         j = find(range2 == param2);
%         k = find(range3 == param3);
%
%         HolderLower3D(i, j, k) = holderInterval(1);
%         HolderUpper3D(i, j, k) = holderInterval(2);
%         HolderDiff3D(i, j, k) = holderInterval(2) - holderInterval(1);
%
%     catch e
%         % Record as NaN if calculation fails
%         holderLower_flat(idx) = NaN;
%         holderUpper_flat(idx) = NaN;
%         holderDiff_flat(idx) = NaN;
%
%         warning('Calculation failed for %s = %.4f, %s = %.4f, %s = %.4f: %s', ...
%             param1Name, param1, param2Name, param2, param3Name, param3, e.message);
%     end
% end
%
% % Close progress bar
% close(waitbarHandle);
%
% % Calculate interval width (absolute value)
% holderDiff_flat = abs(holderUpper_flat - holderLower_flat);
%
% % Find top 5 points with largest interval width
% [sortedDiffs, sortedIndices] = sort(holderDiff_flat, 'descend');
% numPoints = min(5, length(sortedIndices));
% topIndices = sortedIndices(1:numPoints);
%
% % Initialize parameter values and widths
% paramValues = cell(numPoints, 1);
% diffValues = sortedDiffs(1:numPoints);
%
% % Output top 5 points with largest interval width
% fprintf('\nTop %d points with largest interval width:\n', numPoints);
% for i = 1:numPoints
%     idx = topIndices(i);
%     param1 = X_flat(idx);
%     param2 = Y_flat(idx);
%     param3 = Z_flat(idx);
%
%     fprintf('%s = %.6f, %s = %.6f, %s = %.6f, Upper Bound = %.6f, Lower Bound = %.6f, Width = %.6f\n', ...
%         paramNames{1}, param1, paramNames{2}, param2, paramNames{3}, param3, ...
%         holderUpper_flat(idx), holderLower_flat(idx), holderDiff_flat(idx));
%
%     paramValues{i} = sprintf('(%s=%.2f,%s=%.2f,%s=%.2f)', ...
%         paramNames{1}, param1, paramNames{2}, param2, paramNames{3}, param3);
% end
%
% % Plot bar chart of top 5 points with largest interval width
% plotTopDifferences(paramValues, diffValues, titleStr, outputPrefix, '', '', useLaTeX, saveFigures);
%
% % Filter out NaN points for plotting
% validIdx = ~isnan(holderLower_flat);
%
% % Plot Hölder lower bound 3D scatter
% fig1 = figure('Name', [maskFuncName, ' Hölder Lower Bound 3D Scatter']);  % Set figure name for identification
% scatter3(X_flat(validIdx), Y_flat(validIdx), Z_flat(validIdx), 30, holderLower_flat(validIdx), 'filled');
% colormap('jet');
% colorbar;
% xlabel(['$', latexParam1Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
% ylabel(['$', latexParam2Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
% zlabel(['$', latexParam3Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
% grid on;
% view(3); % Set default 3D view angle
% % Save 3D scatter plot of lower bound
% saveImageWithoutTitle(fig1, [outputPrefix, '_HolderLower_3D_Scatter'], {'emf', 'pdf'}, saveFigures, 'Hölder lower bound 3D scatter plot');
% title([titleStr, ' (Hölder Lower Bound 3D Scatter Plot)'], 'FontSize', 14, 'Interpreter', interpreter);
%
% % Plot Hölder interval width 3D scatter
% figure;
% scatter3(X_flat(validIdx), Y_flat(validIdx), Z_flat(validIdx), 30, holderDiff_flat(validIdx), 'filled');
% colormap('jet');
% colorbar;
% xlabel(['$', latexParam1Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
% ylabel(['$', latexParam2Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
% zlabel(['$', latexParam3Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
% % Save 3D scatter plot of interval width
% saveFigure([outputPrefix, '_HolderDiff_3D_Scatter'], {'emf', 'pdf'});
% title([titleStr, ' (Hölder Interval Width 3D Scatter Plot)'], 'FontSize', 14, 'Interpreter', interpreter);
% grid on;
% view(3); % Set 3D view angle
%
% % Find maximum Hölder lower bound and its position
% [maxLower, maxLowerIdx] = max(holderLower_flat);
% fprintf('Maximum Hölder Lower Bound: %.6f, Corresponding Parameters: %s = %.4f, %s = %.4f, %s = %.4f\n', ...
%     maxLower, param1Name, X_flat(maxLowerIdx), param2Name, Y_flat(maxLowerIdx), param3Name, Z_flat(maxLowerIdx));
%
% % Save 3D data to MAT file
% save([outputPrefix, '_3D_HolderData.mat'], 'X_flat', 'Y_flat', 'Z_flat', ...
%     'holderLower_flat', 'holderUpper_flat', 'holderDiff_flat', ...
%     'HolderLower3D', 'HolderUpper3D', 'HolderDiff3D');
% fprintf('3D data saved to file: %s_3D_HolderData.mat\n', outputPrefix);
%
% % Plot isosurface - show regions with high Hölder lower bound
% figure;
% % Calculate isosurface threshold (80% of max lower bound)
% holderThreshold = max(holderLower_flat) - (max(holderLower_flat) - min(holderLower_flat)) * 0.2;
%
% % Adjust threshold if too few points (ensure valid isosurface)
% if sum(holderLower_flat >= holderThreshold) < 10
%     holderThreshold = max(holderLower_flat) - (max(holderLower_flat) - min(holderLower_flat)) * 0.3;
% end
%
% % Attempt to plot isosurface
% try
%     p = patch(isosurface(reshape(X_flat, size(HolderLower3D)), ...
%         reshape(Y_flat, size(HolderLower3D)), ...
%         reshape(Z_flat, size(HolderLower3D)), ...
%         HolderLower3D, holderThreshold));
%
%     % Set isosurface color and transparency
%     p.FaceColor = 'red';
%     p.EdgeColor = 'none';
%     p.FaceAlpha = 0.7;  % Set transparency
%
%     % Set axis labels for display
%     xlabel(['$', latexParam1Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
%     ylabel(['$', latexParam2Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
%     zlabel(['$', latexParam3Name, '$'], 'FontSize', 12, 'Interpreter', interpreter);
%
%     view(3);  % Set 3D view angle
%     grid on;
%     daspect([1 1 1]);  % Set equal axis scale
%     camlight;  % Add light source
%     lighting gouraud;  % Use Gouraud shading
%
%     % Save isosurface plot
%     saveFigure([outputPrefix, '_HolderLower_Isosurface'], {'emf', 'pdf'});
%     title([titleStr, sprintf(' (Hölder Lower Bound Isosurface = %.4f)', holderThreshold)], 'FontSize', 14, 'Interpreter', interpreter);
% catch e
%     warning('Isosurface plotting failed: %s', e.message);
% end
%
%
% end
%
% function result = interpolateExcludedPoints(range, holderMatrix, isInterpolated)
% % Interpolate missing values for excluded points
% result = holderMatrix;
%
% if any(isInterpolated)
%     for i = 1:length(range)
%         if isInterpolated(i)
%             % Find left and right valid neighbors
%             leftIdx = find(~isInterpolated(1:i-1), 1, 'last');
%             rightIdx = find(~isInterpolated(i+1:end), 1, 'first') + i;
%
%             % Interpolate based on available neighbors
%             if ~isempty(leftIdx) && ~isempty(rightIdx)
%                 % Linear interpolation - interpolate lower and upper bounds separately
%                 x = [range(leftIdx), range(rightIdx)];
%
%                 % Interpolate lower bound
%                 y_lower = [holderMatrix(leftIdx,1), holderMatrix(rightIdx,1)];
%                 result(i,1) = interp1(x, y_lower, range(i));
%
%                 % Interpolate upper bound
%                 y_upper = [holderMatrix(leftIdx,2), holderMatrix(rightIdx,2)];
%                 result(i,2) = interp1(x, y_upper, range(i));
%             elseif ~isempty(leftIdx)
%                 % Only left neighbor available - use left value
%                 result(i,1) = holder
%                 Matrix(leftIdx,1);
%                 result(i,2) = holderMatrix(leftIdx,2);
%             elseif ~isempty(rightIdx)
%                 % Only right neighbor available - use right value
%                 result(i,1) = holderMatrix(rightIdx,1);
%                 result(i,2) = holderMatrix(rightIdx,2);
%             end
%
%             fprintf('Info: Interpolated missing data at parameter = %.5f\n', range(i));
%         end
%     end
% end
% end
%
%
%
% function printMaxValues(range, holderMatrix, isInterpolated)
% % Print maximum values and corresponding parameter positions
% % Find maximum Hölder upper bound and its parameter
% [maxHolderUpper, maxIndexUpper] = max(holderMatrix(:,2));
% maxParamUpper = range(maxIndexUpper);
%
% % Print upper bound info
% fprintf('Maximum Hölder Upper Bound: %f, Corresponding Parameter: %f\n', maxHolderUpper, maxParamUpper);
% if isInterpolated(maxIndexUpper)
%     fprintf('Note: Maximum upper bound comes from interpolated data\n');
% end
%
% % Find maximum Hölder lower bound and its parameter
% [maxHolderLower, maxIndexLower] = max(holderMatrix(:,1));
% maxParamLower = range(maxIndexLower);
% fprintf('Maximum Hölder Lower Bound: %f, Corresponding Parameter: %f\n', maxHolderLower, maxParamLower);
% if isInterpolated(maxIndexLower)
%     fprintf('Note: Maximum lower bound comes from interpolated data\n');
% end
% end
%
% function saveData(range, holderMatrix, isInterpolated, outputPrefix)
% % Save calculation data to MAT file
% save([outputPrefix, '_Data.mat'], 'range', 'holderMatrix', 'isInterpolated');
% fprintf('Data saved to file: %s_Data.mat\n', outputPrefix);
% end
%
% function saveFigure(filename, formats)
% % Save current figure to specified file formats
% for i = 1:length(formats)
%     format = formats{i};
%     exportgraphics(gcf, [filename, '.', format], 'ContentType', 'vector');
%     fprintf('Figure saved as: %s.%s\n', filename, format);
% end
% end
%
% % function saveImageWithoutTitle(fig, filename, formats, saveFigures, figTypeDesc, isSaveAsGrayscale)
% %     % Save figure without title (for consistent image exports)
% %     % Inputs:
% %     %   fig - Figure handle
% %     %   filename - File name prefix (without extension)
% %     %   formats - List of file formats, e.g. {'emf', 'pdf'}
% %     %   saveFigures - Boolean flag for saving
% %     %   figTypeDesc - Description of figure type
% %     if ~saveFigures
% %         fprintf('Skipping figure save: %s (user disabled saving)\n', figTypeDesc);
% %         return;
% %     end
%
% %     % Temporarily hide all titles to export title-free version
% %     titleObjs = findall(fig, 'Type', 'title');
%
% %     % Store original visibility states
% %     visibleStates = get(titleObjs, 'Visible');
%
% %     % Hide all titles
% %     for i = 1:length(titleObjs)
% %         set(titleObjs(i), 'Visible', 'off');
% %     end
%
%
% %     % Export to each specified format
% %     for i = 1:length(formats)
% %         format = formats{i};
% %         try
% %             exportgraphics(fig, [filename, '.', format], 'ContentType', 'vector');
% %             fprintf('Figure saved (without title): %s.%s\n', filename, format);
% %         catch e
% %             warning('Failed to save figure (%s.%s): %s', filename, format, e.message);
% %         end
% %     end
%
% %     % Restore original title visibility
% %     if ~iscell(visibleStates) && length(titleObjs) == 1
% %         set(titleObjs, 'Visible', visibleStates);
% %     else
% %         for i = 1:length(titleObjs)
% %             set(titleObjs(i), 'Visible', visibleStates{i});
% %         end
% %     end
% % end
% function saveImageWithoutTitle(fig, filename, formats, saveFigures, figTypeDesc, isSaveAsGrayscale)
% % Save figure without title (for consistent image exports)
% % Inputs:
% %   fig - Figure handle
% %   filename - File name prefix (without extension)
% %   formats - List of file formats, e.g. {'emf', 'pdf'}
% %   saveFigures - Boolean flag for saving
% %   figTypeDesc - Description of figure type
% if ~saveFigures
%     fprintf('Skipping figure save: %s (user disabled saving)\n', figTypeDesc);
%     return;
% end
%
%
% % isSaveAsGrayscale = true;  % 控制是否灰度保存（true=灰度，false=彩色）
% % filename = 'limitBasicFunction_';  % 你的保存前缀（原代码中已定义）
% % filename = [filename, currentMaskName];  % 拼接完整前缀（和你原逻辑一致）
% % formats = {'emf', 'pdf'};  % 保存格式（和你原逻辑一致）
% % fig = gcf;  % 图形句柄（原代码中用 fig，无需改为 figHandle，封装函数兼容）
%
% % ---------------------- 原有的「隐藏标题」逻辑（保留不变）----------------------
% titleObjs = findall(fig, 'Type', 'title');  % 找到所有标题对象
% visibleStates = get(titleObjs, 'Visible');  % 保存原始可见性
%
% % 隐藏所有标题
% for i = 1:length(titleObjs)
%     set(titleObjs(i), 'Visible', 'off');
% end
% drawnow;  % 刷新图形，确保标题已隐藏
%
% % ---------------------- 核心：替换原保存逻辑为封装函数（兼容灰度/彩色）----------------------
% try
%     if isSaveAsGrayscale
%         % 灰度保存：调用封装函数，传入灰度参数
%         saveFigureWithGrayscale(fig, filename, formats, isSaveAsGrayscale, ...
%             'GrayValue', 0.3);  % 可调整灰度值（0~1）
%     else
%         for i = 1:length(formats)
%             format = formats{i};
%
%             exportgraphics(fig, [filename, '.', format], 'ContentType', 'vector');
%             fprintf('Figure saved (without title): %s.%s\n', filename, format);
%
%         end
%     end
%     fprintf('Figure saved (without title): %s.%s\n', filename, strjoin(formats, ', '));
% catch e
%     warning('Failed to save figure (without title): %s', e.message);
% end
%
% % ---------------------- 原有的「恢复标题」逻辑（保留不变）----------------------
% if ~iscell(visibleStates) && length(titleObjs) == 1
%     set(titleObjs, 'Visible', visibleStates);
% else
%     for i = 1:length(titleObjs)
%         set(titleObjs, 'Visible', visibleStates{i});
%     end
% end
% drawnow;  % 刷新图形，恢复标题显示
% end
%
% function latexStr = toLatex(paramName)
% % Convert parameter name to LaTeX format
% % Example: 'alpha' -> '\alpha', 'beta' -> '\beta', 'mu' -> '\mu'
%
% % Define Greek letter mappings
% greekLetters = struct(...
%     'alpha', '\alpha', ...
%     'beta', '\beta', ...
%     'gamma', '\gamma', ...
%     'delta', '\delta', ...
%     'epsilon', '\epsilon', ...
%     'varepsilon', '\varepsilon', ...
%     'zeta', '\zeta', ...
%     'eta', '\eta', ...
%     'theta', '\theta', ...
%     'vartheta', '\vartheta', ...
%     'iota', '\iota', ...
%     'kappa', '\kappa', ...
%     'lambda', '\lambda', ...
%     'mu', '\mu', ...
%     'nu', '\nu', ...
%     'xi', '\xi', ...
%     'pi', '\pi', ...
%     'varpi', '\varpi', ...
%     'rho', '\rho', ...
%     'varrho', '\varrho', ...
%     'sigma', '\sigma', ...
%     'varsigma', '\varsigma', ...
%     'tau', '\tau', ...
%     'upsilon', '\upsilon', ...
%     'phi', '\phi', ...
%     'varphi', '\varphi', ...
%     'chi', '\chi', ...
%     'psi', '\psi', ...
%     'omega', '\omega', ...
%     'Gamma', '\Gamma', ...
%     'Delta', '\Delta', ...
%     'Theta', '\Theta', ...
%     'Lambda', '\Lambda', ...
%     'Xi', '\Xi', ...
%     'Pi', '\Pi', ...
%     'Sigma', '\Sigma', ...
%     'Upsilon', '\Upsilon', ...
%     'Phi', '\Phi', ...
%     'Psi', '\Psi', ...
%     'Omega', '\Omega' ...
%     );
%
% % Check if parameter name is a Greek letter
% if isfield(greekLetters, paramName)
%     latexStr = greekLetters.(paramName);
% else
%     % Handle subscripts (e.g., 'alpha_1' -> '\alpha_{1}' or 'alpha1' -> '\alpha_{1}')
%     if contains(paramName, '_')
%         % Split on underscore for explicit subscript (e.g., 'alpha_1')
%         parts = strsplit(paramName, '_');
%
%         % Convert base part if it's a Greek letter
%         if isfield(greekLetters, parts{1})
%             firstPart = greekLetters.(parts{1});
%         else
%             firstPart = parts{1};
%         end
%
%         % Format LaTeX subscript
%         latexStr = [firstPart, '_{', parts{2}, '}'];
%     else
%         % Check for implicit subscript (e.g., 'alpha1' -> 'alpha' + '1')
%         matches = regexp(paramName, '([a-zA-Z]+)(\d+)', 'tokens');
%         if ~isempty(matches) && length(matches{1}) == 2
%             base = matches{1}{1};
%             subscript = matches{1}{2};
%
%             % Convert base to Greek if needed
%             if isfield(greekLetters, base)
%                 latexStr = [greekLetters.(base), '_{', subscript, '}'];
%             else
%                 latexStr = [base, '_{', subscript, '}'];
%             end
%         else
%             % No subscript - use original name
%             latexStr = paramName;
%         end
%     end
% end
% end
%
% % Supplementary function: plotTopDifferences - plots bar chart of top interval widths
% % Used to highlight key points with largest Hölder interval widths in 1D/2D/3D cases
% function plotTopDifferences(xValues, differences, titleStr, outputPrefix, paramName, latexParamName, useLaTeX, saveFigures)
% % Plot bar chart of top interval widths
% fig = figure('Name', 'Top Interval Widths Bar Chart');
%
% % Handle different x-value types (numeric vs. cell strings)
% if iscell(xValues)
%     % Categorical x-values (e.g., parameter pairs/triplets)
%     bar(differences);
%     set(gca, 'XTick', 1:length(xValues), 'XTickLabel', xValues);
%     xtickangle(45);  % Rotate labels for readability
% else
%     % Numeric x-values (single parameter case)
%     bar(1:length(differences), differences);
%     set(gca, 'XTick', 1:length(differences));
%     xticklabels(arrayfun(@(x) sprintf('%.3f', x), xValues, 'UniformOutput', false));
% end
%
% % Set plot labels and title
% title([titleStr, ' - Top Interval Widths'], 'FontSize', 14);
% ylabel('Interval Width', 'FontSize', 12);
%
% % Add x-label if parameter name is provided
% if ~isempty(paramName)
%     interpreter = 'latex';
%     if ~useLaTeX
%         interpreter = 'none';
%     end
%     xlabel(['$', latexParamName, '$'], 'Interpreter', interpreter, 'FontSize', 12);
% else
%     xlabel('Parameter Position', 'FontSize', 12);
% end
%
% % Add grid and value labels on bars
% grid on;
% for i = 1:length(differences)
%     text(i, differences(i) + max(differences)*0.02, sprintf('%.4f', differences(i)), ...
%         'HorizontalAlignment', 'center', 'FontSize', 10);
% end
%
% % Save plot if enabled
% % if saveFigures
% %     saveImageWithoutTitle(fig, [outputPrefix, '_TopDifferences'], {'emf', 'pdf'}, saveFigures, 'Top Interval Widths Bar Chart');
% % end
% end