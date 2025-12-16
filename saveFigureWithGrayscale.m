function saveFigureWithGrayscale(figHandle, savePrefix, formats, isGrayscale, varargin)
    % 功能：将图形保存为彩色或灰度模式（支持线图/填充图/曲面图）
    % 输入参数：
    %   figHandle    - 图形句柄（如 gcf）
    %   savePrefix   - 保存文件名前缀（不含后缀，如 'refinedControlPolygon_MaskA_Subdivision3Times'）
    %   formats      - 保存格式列表（如 {'emf', 'pdf'}）
    %   isGrayscale  - 逻辑值，是否灰度保存（true=灰度，false=彩色）
    %   varargin     - 可选参数（键值对）：
    %                 - 'GrayValue'：线图统一灰度值（0~1，默认 0.3）
    %                 - 'UseGradient'：是否用灰度渐变区分多条线（true/false，默认 false）
    %                 - 'GradientRange'：灰度渐变范围（如 [0.2, 0.8]，默认 [0.2, 0.8]）
    
    % ---------------------- 步骤1：解析可选参数（默认值设置）----------------------
    p = inputParser;
    p.addParameter('GrayValue', 0.3, @(x) x>=0 && x<=1);          % 统一灰度值（0=黑，1=白）
    p.addParameter('UseGradient', false, @islogical);             % 是否灰度渐变
    p.addParameter('GradientRange', [0.2, 0.8], @(x) length(x)==2);% 渐变范围
    parse(p, varargin{:});
    grayValue = p.Results.GrayValue;
    useGradient = p.Results.UseGradient;
    gradRange = p.Results.GradientRange;
    
    % ---------------------- 步骤2：保存所有原始属性（核心：避免副作用）----------------------
    % 1. 保存 figure 级原始 colormap（解决 originalCMap 未定义问题）
    originalFigCMap = colormap(figHandle);
    
    % 2. 保存所有绘图对象（line/patch/surface）的原始属性
    allObjs = findobj(figHandle, 'Type', {'line', 'patch', 'surface'});
    originalObjProps = cell(length(allObjs), 1);  % 存储每个对象的原始属性
    
    for idx = 1:length(allObjs)
        obj = allObjs(idx);
        objType = get(obj, 'Type');
        switch objType
            case 'line'
                % 线图：保存原始 Color 属性
                originalObjProps{idx} = get(obj, 'Color');
            case {'patch', 'surface'}
                % 填充/曲面：保存原始 Colormap、FaceColor、EdgeColor
                originalObjProps{idx}.CMap = colormap(obj);
                originalObjProps{idx}.FaceColor = get(obj, 'FaceColor');
                originalObjProps{idx}.EdgeColor = get(obj, 'EdgeColor');
        end
    end
    
    % ---------------------- 步骤3：应用灰度设置（仅当 isGrayscale=true 时）----------------------
    if isGrayscale
        % 3.1 处理线图（核心：修改 Color 为灰度）
        lineObjs = findobj(figHandle, 'Type', 'line');
        nLines = length(lineObjs);
        if nLines > 0
            if useGradient
                % 方案：多条线用灰度渐变（区分线条）
                grayLevels = linspace(gradRange(1), gradRange(2), nLines);
                for i = 1:nLines
                    set(lineObjs(i), 'Color', [grayLevels(i), grayLevels(i), grayLevels(i)]);
                end
            else
                % 方案：所有线统一灰度（默认）
                set(lineObjs, 'Color', [grayValue, grayValue, grayValue]);
            end
        end
        
        % 3.2 处理 patch/surface（填充/曲面图）
        patchSurfaceObjs = findobj(figHandle, 'Type', {'patch', 'surface'});
        if ~isempty(patchSurfaceObjs)
            set(patchSurfaceObjs, 'FaceColor', 'flat', 'Colormap', gray(256));
        end
        
        % 3.3 强制刷新图形（确保颜色修改生效，避免 exportgraphics 捕获旧颜色）
        drawnow;
    end
    
    % ---------------------- 步骤4：循环保存图形 ----------------------
    for i = 1:length(formats)
        fmt = formats{i};
        savePath = [savePrefix, '.', fmt];  % 拼接完整路径（前缀+后缀）
        % 保存（矢量图/位图自动适配）
        exportgraphics(figHandle, savePath, 'ContentType', 'vector');
    end
    
    % ---------------------- 步骤5：恢复原始属性（关键！无副作用）----------------------
    % 5.1 恢复 figure 级 colormap
    colormap(figHandle, originalFigCMap);
    
    % 5.2 恢复每个对象的原始属性
    for idx = 1:length(allObjs)
        obj = allObjs(idx);
        objType = get(obj, 'Type');
        switch objType
            case 'line'
                set(obj, 'Color', originalObjProps{idx});
            case {'patch', 'surface'}
                colormap(obj, originalObjProps{idx}.CMap);
                set(obj, 'FaceColor', originalObjProps{idx}.FaceColor);
                set(obj, 'EdgeColor', originalObjProps{idx}.EdgeColor);
        end
    end
    
    % 刷新恢复后的图形
    drawnow;
end