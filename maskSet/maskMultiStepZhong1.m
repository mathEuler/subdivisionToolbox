function mask = maskMultiStepZhong1(alpha)
% MASKMULTISTEPZHONG1 creates a multi-step mask for image segmentation.
%   image: input image
%   steps: number of steps for the multi-step process

% Initialize mask
mask = [
(3+8*alpha)/432,
(-3-4*alpha)/216,
-1/16,
(-33-16*alpha)/432,
(57+16*alpha)/432,
9/16,
137/144,
137/144,
9/16,
(57+16*alpha)/432,
(-33-16*alpha)/432,
-1/16,
(-3-4*alpha)/216,
(3+8*alpha)/432
];
end

