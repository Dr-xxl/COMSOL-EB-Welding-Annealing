%% ========================================================================
% RECRYSTALLIZATION KINETICS MODEL (JMAK)
% Grain Size Evolution During Annealing
% =========================================================================

function [results] = recrystallization_kinetics(T_celsius, t_array, mat)
    
    T_K = T_celsius + 273.15;
    K_T = mat.K_recrys(T_K);
    
    fprintf('\n==== RECRYSTALLIZATION KINETICS ====\n');
    fprintf('Temperature: %.0f C\n', T_celsius);
    fprintf('K(T) = %.4e [1/s^%.1f]\n', K_T, mat.recrys.n_avrami);
    
    X_recrys = 1 - exp(-K_T .* t_array.^mat.recrys.n_avrami);
    
    d0_weld = mat.grain.d_as_welded;
    d_recrys = mat.grain.d_recrys_weld;
    d_grain = d0_weld + mat.grain.beta_growth .* X_recrys .* (d_recrys - d0_weld);
    
    d_grain_um = d_grain * 1e6;
    HV_pred = mat.hardness.HV_matrix + mat.hardness.k_H ./ sqrt(d_grain_um);
    
    t_95_recrys = ((-log(1 - 0.95)) / K_T)^(1/mat.recrys.n_avrami);
    
    results.X_recrys = X_recrys;
    results.d_grain = d_grain;
    results.d_grain_um = d_grain_um;
    results.HV_pred = HV_pred;
    results.t_array = t_array;
    results.T_celsius = T_celsius;
    results.T_K = T_K;
    results.K_T = K_T;
    results.t_95_recrys = t_95_recrys;
    results.d_initial = d0_weld;
    results.d_recrys_target = d_recrys;
    
    fprintf('D(initial) = %.2f um\n', d0_weld*1e6);
    fprintf('D(recrystallized) = %.2f um\n', d_recrys*1e6);
    fprintf('Time for 95 recrystallization: %.1f s (%.2f min)\n', ...
        t_95_recrys, t_95_recrys/60);
    fprintf('Final hardness (at X=1): %.2f HV\n', HV_pred(end));
    fprintf('Initial hardness (at X=0): %.2f HV\n', HV_pred(1));
    
end
