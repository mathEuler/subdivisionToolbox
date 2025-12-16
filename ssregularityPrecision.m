function [ al, al_interval ] = ssregularityPrecision( S, precision)
% Computes the convergence/Hoelder regularity of a subdivision scheme
% [ al, al_interval ] = ssregularityPrecision( S, [options] )
% Input :
%   S               cell array of subdivision schemes as returned by `getS`, multiple subdivision scheme, OR
%                   something which `getS` accepts
%
% Options:
%  'verbose',val    verbose level
%
% Output:
%   al              The minimum value of the regularity of the scheme
%   al_interval     The complete interval [min, max] of the regularity

   %global precision;
%    [verbose, varargin] = parsem( {'verbose','v'}, varargin, 1 );
%    [jsropt, varargin] = parsem( {'jsropt','jsr'}, varargin, 1 );
   
   %S = varargin{1};
   jsropt = 1;
   verbose = 1;

      
    S = getS( S, 'v',verbose );
    [T,Om] = transitionmatrix( S );
    Vt = constructVt( Om );
    for i = numel(Vt):-1:1;
        [TVt, TT, ~, ~, ~, flag] =  restrictmatrix( T, Vt{i}, 'v',verbose-1 );  %#ok<ASGLU>
        if( flag );
            break; end;
    end
    %Vt = Vt{i};
    % Qiwf 2025.3.6 added,
    % old: al = ipa (TVt, 'v', verbose, jsropt {:} ); 
    % When jsropt == 1, an error is reported, and jsropt has no requirements when guessing is possible, so a judgment is added. 
    % If it is 1, it will not be added.
    if jsropt==1
        %al = ipa( TVt, 'v',verbose,'delta',0.9);
        al = ipa(TVt, 'delta', 1-precision/10, ...
                       'epsspectralradius', precision, ...
                       'epseigenplane', precision, ...
                       'epsequal', precision,'v',0);
                       
    else
        al = ipa( TVt, 'v',verbose, jsropt{:}  );
    end
    Mmax = max( cellfun( @(x) abs(det(x)), S(:,2) ) );
    
    % 计算原始的区间值
    al_original = sort( -log(al)/log(Mmax) );
    
    % 显示原始区间
    disp(['原始区间 a1: [', num2str(al_original(1)), ', ', num2str(al_original(end)), ']']);
    
    % 返回完整区间    
    if length(al_original) > 1
        % 保存完整区间
        al_interval = [al_original(1), al_original(end)];
        disp(['区间: [', num2str(al_interval(1)), ', ', num2str(al_interval(2)), ']']);
        
        % 返回最小值作为主返回值
        al = al_original(1);
    else
        al = al_original;
        al_interval = [al, al]; % 当不是区间时，上下界相同
    end

end

function dummy; end  %#ok<DEFNU>  % Generates an error, if the 'end' of a function is missing.
%#ok<*NOSEL,*NOSEMI,*ALIGN>
