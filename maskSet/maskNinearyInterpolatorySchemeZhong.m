function mask_vector = maskNinearyInterpolatorySchemeZhong(b_minus1)
% maskNinearyInterpolatorySchemeZhong - Returns the mask vector for the nine-ary
mask_vector = [
    (3 + 8*b_minus1)^2/186624;
    (-9 - 36*b_minus1 - 32*b_minus1^2)/93312;
    (-3 - 8*b_minus1)/6912;
    (-39 - 128*b_minus1 - 64*b_minus1^2)/62208;
    (69 + 200*b_minus1 + 64*b_minus1^2)/62208;
    (33 + 80*b_minus1)/6912;
    (675 + 1716*b_minus1 + 64*b_minus1^2)/93312;
    (1053 + 2952*b_minus1 - 128*b_minus1^2)/186624;
    0;
    (-167 - 296*b_minus1)/20736;
    (-217 - 204*b_minus1)/10368;
    (-267 - 64*b_minus1)/6912;
    (-3399 + 312*b_minus1 + 64*b_minus1^2)/62208;
    (-4371 - 528*b_minus1 - 64*b_minus1^2)/62208;
    (-591 - 152*b_minus1)/6912;
    (-2703 - 1068*b_minus1 - 32*b_minus1^2)/31104;
    (-3633 - 2112*b_minus1 + 64*b_minus1^2)/62208;
    0;
    (7461 + 2376*b_minus1 - 128*b_minus1^2)/93312;
    (8955 + 2004*b_minus1 + 64*b_minus1^2)/46656;
    43/128 + (5*b_minus1)/216;
    (15165 - 184*b_minus1 + 64*b_minus1^2)/31104;
    (19809 + 256*b_minus1 - 64*b_minus1^2)/31104;
    (2709 - 8*b_minus1)/3456;
    (42399 - 324*b_minus1 - 32*b_minus1^2)/46656;
    (91521 + 624*b_minus1 + 64*b_minus1^2)/93312;
    1;
    (91521 + 624*b_minus1 + 64*b_minus1^2)/93312;
    (42399 - 324*b_minus1 - 32*b_minus1^2)/46656;
    (2709 - 8*b_minus1)/3456;
    (19809 + 256*b_minus1 - 64*b_minus1^2)/31104;
    (15165 - 184*b_minus1 + 64*b_minus1^2)/31104;
    43/128 + (5*b_minus1)/216;
    (8955 + 2004*b_minus1 + 64*b_minus1^2)/46656;
    (7461 + 2376*b_minus1 - 128*b_minus1^2)/93312;
    0;
    (-3633 - 2112*b_minus1 + 64*b_minus1^2)/62208;
    (-2703 - 1068*b_minus1 - 32*b_minus1^2)/31104;
    (-591 - 152*b_minus1)/6912;
    (-4371 - 528*b_minus1 - 64*b_minus1^2)/62208;
    (-3399 + 312*b_minus1 + 64*b_minus1^2)/62208;
    (-267 - 64*b_minus1)/6912;
    (-217 - 204*b_minus1)/10368;
    (-167 - 296*b_minus1)/20736;
    0;
    (1053 + 2952*b_minus1 - 128*b_minus1^2)/186624;
    (675 + 1716*b_minus1 + 64*b_minus1^2)/93312;
    (33 + 80*b_minus1)/6912;
    (69 + 200*b_minus1 + 64*b_minus1^2)/62208;
    (-39 - 128*b_minus1 - 64*b_minus1^2)/62208;
    (-3 - 8*b_minus1)/6912;
    (-9 - 36*b_minus1 - 32*b_minus1^2)/93312;
    (3 + 8*b_minus1)^2/186624
];
end
