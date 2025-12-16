% examples.m - Examples of using renderHolderExponents with mask34Vect

% Close all figures and clear workspace
clc;
close all;
clear all;
format long;



currentMaskName = 'maskTernaryzhong'; 
yAxisLabel = 'Hölder指数';
paraName = "b_{-1}";
alphaRange = -1.5:0.1:1.5;
% Get current date for output directory

outputDir = fullfile(fileparts(mfilename('fullpath')), ['output_' currentMaskName ]);
if (~exist(outputDir, 'dir'))
    mkdir(outputDir);
end


currentMask = str2func(currentMaskName); 
maskVector = currentMask(0.1); % Example usage with alpha = 0.1
maskVector =maskVector(:);
nSubdivisionTimes = 7;
diffOrder = 0;
controlPolygon = load('controlPolygonData\zhexianCurve.txt');
oddN=7;
diracComb = zeros(oddN,1);
diracComb(ceil(oddN/2))=1;

controlPolygon2 =[((1:oddN)-ceil(oddN/2))',diracComb]


maskSupport = [-floor((length(maskVector)-1)/2),ceil((length(maskVector)-1)/2)]; 
arity = sum(maskVector);% Verify if arity is greater than or equal to 2
% Use mod(arity, 1) == 0 to check if it's an integer
% Or use abs(arity - round(arity)) < eps to handle potential floating point errors
is_integer = abs(arity - round(arity)) < 10^(-8); % Check if it's close to an integer
is_valid_arity = is_integer && arity >= 2;
if is_valid_arity
    arity = round(arity);
else
    error('The arity (%g) must be an integer greater than or equal to 2. Check your maskVector data.', arity);
end

 S = getS('a', maskVector, 'M', arity);
 precision = 1e-12;
 %[holderLowerBound, holderInterval] = ssregularityPrecision(S, precision);
 paramValues=[-0.2,-0.1,0,0.1, 0.2];
 paramValues = [-0.1]
for i = 1:length(paramValues)
        maskMatrix(i, :) = currentMask(paramValues(i));
    end
fig1 = plotLimitBasicfunction(arity, currentMaskName,maskMatrix, maskSupport, diffOrder, paramValues);

figure,limitCurveRefiningCertainTimes(arity,maskVector, controlPolygon, nSubdivisionTimes)

% renderHolderExponents(currentMask, {alphaRange},...
%     'Arity', arity, ...  % Set arity to 4 for 4-point scheme
%     'Precision', 1e-10, ...
%     'ParamNames', {paraName}, ...
%     'yAxisLabel', yAxisLabel);

% Create a new figure for limitCurveRefiningCertainTimes


% Call limitCurveRefiningCertainTimes
%fig2 = figure;limitCurveRefiningCertainTimes(arity, maskVector, controlPolygon, nSubdivisionTimes);
% Example 1: Basic usage with mask34Vect
% Define the parameter range for alpha
% alphaRange = -0.2:0.05:0.2;
% betaRange = 0.3:0.005:0.38;

% % Get the function name of currentMask
% currentMaskName = func2str(currentMask);

% % Call renderHolderExponents with mask34Vect
% renderHolderExponents(currentMask, {alphaRange, betaRange},...
%     'Arity', 6, ...  % Set arity to 4 for 4-point scheme
%     'Title', ['Holder Regularity for ', currentMaskName],  ...
%     'Precision', 1e-10, ...
%     'ParamNames', {"mu", "alpha"}, ...
%     'OutputPrefix', fullfile(outputDir, [currentMaskName, '_holder']));

% %% 2D parameter scan
% alphaRange = -2:1:2;
% betaRange = -2:1:2; % Example beta range, adjust as needed
% cRange = -2:1:2; % Example c range, adjust as needed

% % Call renderHolderExponents with mask34Vect
% renderHolderExponents(@maskSixPointsArity6Zhong, {alphaRange, betaRange, cRange}, ...
%     'Arity', 7, ...  % Set arity to 4 for 4-point scheme
%     'Title', 'Holder Regularity for mask34Vect', ...
%     'Precision', 1e-10, ...
%     'ParamNames', {"mu", "alpha", "beta"}, ...
%     'SaveFigures', false, ...
%     'OutputPrefix', fullfile(outputDir, 'maskSixPoints_holder'));

% Example 2: With excluded points if necessary
% Uncomment and adjust if you need to exclude specific values
% excludedAlphas = [0]; % Example: exclude alpha = 0
% renderHolderExponents(@mask34Vect, {alphaRange}, ...
%     'Arity', 4, ...
%     'ExcludePoints', excludedAlphas, ...
%     'Title', 'Hölder Regularity for mask34Vect (with exclusions)', ...
%     'OutputPrefix', 'mask34Vect_holder_excl');

% Example 3: With finer resolution in an interesting region
% fineAlphaRange = -0.5:0.01:0.5;
% renderHolderExponents(@mask34Vect, {fineAlphaRange}, ...
%     'Arity', 4, ...
%     'Title', 'Hölder Regularity for mask34Vect (Fine Resolution)', ...
%     'OutputPrefix', 'mask34Vect_holder_fine');