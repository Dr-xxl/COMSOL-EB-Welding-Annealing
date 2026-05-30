%% ========================================================================
% STRESS RELAXATION MODEL (NORTON CREEP LAW)
% Residual Stress Relief During Annealing
% =========================================================================

function [results] = stress_relaxation_model(T_celsius, t_array, mat, sigma0)
    
    if nargin < 4
        sigma0 = 50e6;
    end
    
    T_K = T_celsius + 273.15;
    tau_relax = mat.tau_relax(T_K);
    
    fprintf('\n==== STRESS RELAXATION ANALYSIS ====\n');
    fprintf('Temperature: %.0f C (%.2f K)\n', T_celsius, T_K);
    fprintf('Initial stress: %.1f MPa\n', sigma0/1e6);
    fprintf('Relaxation time constant tau(T): %.1f s (%.2f min)\n', ...
        tau_relax, tau_relax/60);
    
    sigma_t = sigma0 * exp(-t_array / tau_relax);
    relax_rate = (1 - sigma_t / sigma0) * 100;
    
    t_50_relax = tau_relax * log(2);
    t_80_relax = tau_relax * log(5);
    t_90_relax = tau_relax * log(10);
    t_95_relax = tau_relax * log(20);
    
    final_stress = sigma_t(end);
    stress_reduction_MPa = (sigma0 - final_stress) / 1e6;
    
    results.sigma_t = sigma_t;
    results.sigma_0 = sigma0;
    results.relax_rate = relax_rate;
    results.tau_relax = tau_relax;
    results.t_array = t_array;
    results.T_celsius = T_celsius;
    results.T_K = T_K;
    results.t_50_relax = t_50_relax;
    results.t_80_relax = t_80_relax;
    results.t_90_relax = t_90_relax;
    results.t_95_relax = t_95_relax;
    results.final_stress = final_stress;
    results.stress_reduction = stress_reduction_MPa;
    results.Q_relax = mat.creep.Q_relax;
    
    fprintf('Time for 50 relaxation: %.1f s (%.2f min)\n', t_50_relax, t_50_relax/60);
    fprintf('Time for 80 relaxation: %.1f s (%.2f min)\n', t_80_relax, t_80_relax/60);
    fprintf('Time for 90 relaxation: %.1f s (%.2f min)\n', t_90_relax, t_90_relax/60);
    fprintf('Time for 95 relaxation: %.1f s (%.2f min)\n', t_95_relax, t_95_relax/60);
    fprintf('\nFinal stress (at end of hold): %.1f MPa\n', final_stress/1e6);
    fprintf('Stress reduction: %.1f MPa (%.1f %%)\n', stress_reduction_MPa, ...
        (1 - final_stress/sigma0)*100);
    
end
