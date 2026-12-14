function dP = master_equation(~, P, GammaZero, DeltaE, kB, T)

    % Master equation with Fermi's golden rule
    GammaPlus = GammaZero / (1 + exp(+1 * DeltaE / kB / T));
    dP = GammaPlus - GammaZero * P;
    
end
