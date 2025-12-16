% examples.m - 主函数：仅定义参数，调用复用函数（无重复逻辑）
clc; close all; clear all; format long;


%% ===================== 1. 掩码函数基础配置（通用） =====================
% 掩码函数名称（需确保该函数已在工作区定义）
maskFuncName = 'maskTemp';     
refineControlPara= 0.3;  %画哪个参数的加细控制网格
% 转换为函数句柄（支持无参调用 currentMask() 或有参调用 currentMask(param)）
currentMask = str2func(maskFuncName);   

%% ===================== 2. 核心参数配置（分场景：无参数/有参数） =====================

%% 场景配置定义
config.A = struct(...
    'holderCalcParamRange', [], ...
    'holderParamName', "", ...
    'limitBasicPlotParamVals', []);

config.B = struct(...
    'holderParamName', "omega", ...
    'holderCalcParamRange', -0.1:0.05:0.1, ...
    'limitBasicPlotParamVals', [-0.1, 23, -50.1,-(12207929/857600)]);

%% 选择场景（只需修改这一行）
activeScenario = 'B';

% 应用配置
cfg = config.(activeScenario);
holderCalcParamRange = cfg.holderCalcParamRange;
holderParamName = cfg.holderParamName;
limitBasicPlotParamVals = cfg.limitBasicPlotParamVals;



%% ===================== 3. 掩码向量生成（适配参数场景） =====================
if isempty(holderCalcParamRange)
    % 无参数场景：无参调用掩码函数
    maskVector = currentMask();          
else
    % 有参数场景：选取Holder计算参数范围的首个值生成掩码向量（可按需修改选取规则）
    maskVector = currentMask(refineControlPara);  
end
maskVector = maskVector(:);  % 转为列向量（适配后续细分/正则性计算逻辑）

%% ===================== 4. 细分/绘图/保存通用配置 =====================
nSubdivisionTimes = 7;                  % 细分次数（控制网格加细程度）
refinePlotParamVals = [-12,-(12207929/857600)];
nSubdivisionTimesVec = [1,5];
diffOrder = 0;                          % 微分阶数（正则性计算用）
isPlotLimitBasicfunction = true;       % 是否绘制limitBasicfunction图（关联2中limitBasicPlotParamVals）
isPlotRefiningControlPolygon = true;   % 是否绘制细分后的极限曲线
isRenderHolderExponent = true;         % 是否生成Holder指数图（关联2中holderCalcParamRange）
isSaveAsGrayscale = false;              % 是否以灰度格式保存图形

%% ===================== 5. 加载控制多边形数据（通用） =====================
controlPolygon = load('controlPolygonData\zhexianCurve.txt');

% 把所有需要的参数传递给复用函数，自动执行后续所有逻辑
%% ===================== 6. 调用核心处理函数 =====================
processMaskAndRender(maskFuncName, maskVector, controlPolygon, ...
                     refinePlotParamVals,nSubdivisionTimesVec, diffOrder, limitBasicPlotParamVals, holderCalcParamRange, holderParamName, ...
                     isPlotLimitBasicfunction, isPlotRefiningControlPolygon, isRenderHolderExponent, isSaveAsGrayscale);

% processMaskAndRender(currentMaskName, currentMask, maskVector, controlPolygon, ...
%                      nSubdivisionTimes, diffOrder, paramValues, alphaRange,paraName,isPlotLimitBasicfunction, isPlotRefiningControlPolygon, isRenderHolderExponent,isSaveAsGrayscale);
