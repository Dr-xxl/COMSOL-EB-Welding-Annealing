%% ========================================================================
% ELECTRICAL CONDUCTIVITY RECOVERY MODEL
% Dislocation Density Reduction + Recrystallization Effects
% =========================================================================

function [results] = conductivity_recovery_model(T_celsius, t_array, mat)
    
    T_K = T_celsius + 273.15;
    
    fprintf('\n==== ELECTRICAL CONDUCTIVITY RECOVERY ====\n');
    fprintf('Temperature: %.0f C\n', T_celsius);
    
    tau_dis = mat.tau_dislocation(T_K);
    rho_dis_t = mat.rho_dis(T_K, t_array);
    
    fprintf('Initial dislocation density: %.2e m-2\n', mat.dislocation.rho0);
    fprintf('Dislocation decay time constant: %.1f s (%.2f min)\n', ...
        tau_dis, tau_dis/60);
    
    K_T = mat.K_recrys(T_K);
    X_recrys_t = 1 - exp(-K_T .* t_array.^mat.recrys.n_avrami);
    
    sigma_welded = mat.sigma_as_welded;
    sigma_annealed = mat.sigma_fully_annealed;
    
    defect_factor = 1 + mat.A_defect * rho_dis_t / mat.dislocation.rho0;
    
    sigma_t = sigma_welded + ...
        (sigma_annealed - sigma_welded) .* X_recrys_t ./ defect_factor;
    
    recovery_rate = (sigma_t - sigma_welded) / (sigma_annealed - sigma_welded) * 100;
    
    t_50_recovery = interp1(recovery_rate, t_array, 50, 'linear', 'extrap');
    t_80_recovery = interp1(recovery_rate, t_array, 80, 'linear', 'extrap');
    
    IACS_standard = 58e6;
    IACS_percent = (sigma_t / IACS_standard) * 100;
    
    results.sigma_t = sigma_t;
    results.sigma_t_IACS = IACS_percent;
    results.rho_dis_t = rho_dis_t;
    results.X_recrys_t = X_recrys_t;
    results.recovery_rate = recovery_rate;
    results.t_array = t_array;
    results.T_celsius = T_celsius;
    results.T_K = T_K;
    results.defect_factor = defect_factor;
    results.tau_dis = tau_dis;
    results.sigma_welded = sigma_welded;
    results.sigma_annealed = sigma_annealed;
    results.t_50_recovery = t_50_recovery;
    results.t_80_recovery = t_80_recovery;
    results.Q_dis = mat.dislocation.Q_dis;
    
    fprintf('Dislocation density at end: %.2e m-2\n', rho_dis_t(end));
    fprintf('Recrystallization fraction at end: %.1f %%\n', X_recrys_t(end)*100);
    fprintf('Final conductivity: %.2e S/m (%.1f %% IACS)\n', sigma_t(end), IACS_percent(end));
    fprintf('Conductivity recovery rate: %.1f %%\n', recovery_rate(end));
    fprintf('Time for 50%% recovery: %.1f s (%.2f min)\n', t_50_recovery, t_50_recovery/60);
    fprintf('Time for 80%% recovery: %.1f s (%.2f min)\n', t_80_recovery, t_80_recovery/60);
    
end
