function maskVector = maskTernaryzhong(b_neg1)
    % maskTernaryzhong - Generates a ternary mask based on the parameter b.
    maskVector =[1/432*(3 + 8*b_neg1), 1/216*(-3 - 4*b_neg1), -1/16, 1/432*(-33 - 16*b_neg1), 1/432*(57 + 16*b_neg1), 9/16, 137/144, 137/144, 9/16, 1/432*(57 + 16*b_neg1), 1/432*(-33 - 16*b_neg1), -1/16, 1/216*(-3 - 4*b_neg1), 1/432*(3 + 8*b_neg1)]

end