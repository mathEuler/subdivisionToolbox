% examples.m - Examples of using renderHolderExponents with mask34Vect

% Close all figures and clear workspace
clc;
close all;
clear all;
format long;

currentMaskName = 'mask35Vect'
paraName = "b_{-1}";
nSubdivisionTimes = 3;
alphaRange = -1.5:0.1:1.5;
paramValues=[-0.2,-0.1,0.3, 0.5];
diffOrder = 0;

currentMask = str2func(currentMaskName); 
maskVector = currentMask(0.1); % Example usage with alpha = 0.1
maskVector =maskVector(:);
controlPolygon = load('controlPolygonData\zhexianCurve.txt');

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

for i = 1:length(paramValues)
        maskMatrix(:,i) = currentMask(paramValues(i));%用列来存储
end
fig1 = plotLimitBasicfunction(arity, currentMaskName,maskMatrix, maskSupport, diffOrder, paramValues);

figure,limitCurveRefiningCertainTimes(arity,maskVector, controlPolygon, nSubdivisionTimes)
renderHolderExponents(currentMask, {alphaRange},...
    'Arity', arity, ...  % Set arity to 4 for 4-point scheme
    'Precision', 1e-10, ...
    'ParamNames', {paraName} ...
  );

