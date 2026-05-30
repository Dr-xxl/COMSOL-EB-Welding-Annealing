%% ========================================================================
% MAIN SIMULATION SCRIPT
% Comprehensive COMSOL-style Analysis for EB-Welded OFC Copper Annealing
% =========================================================================

clear all; close all; clc;

mat = material_parameters();

T_targets = [350, 500, 650, 800];
n_temps = length(T_targets);

results_all = cell(n_temps, 1);
thermal_profiles = cell(n_temps, 1);

t_hold_start = mat.annealing.heating_rate_Ks * 300 * 60;
t_hold_array = linspace(0, mat.annealing.hold_time_sec, 1000);

for i = 1:n_temps
    T_target = T_targets(i);
    fprintf('\n\n');
    fprintf('\n===============================================');
    fprintf('\n  ANNEALING TEMPERATURE: %.0f C', T_target);
    fprintf('\n===============================================\n');
    
    [T_profile, t_total] = annealing_thermal_profile(T_target, mat);
    thermal_profiles{i} = T_profile;
    
    [relax_results] = stress_relaxation_model(T_target, t_hold_array, mat, 50e6);
    [recrys_results] = recrystallization_kinetics(T_target, t_hold_array, mat);
    [cond_results] = conductivity_recovery_model(T_target, t_hold_array, mat);
    
    results_all{i}.T_target = T_target;
    results_all{i}.t_hold = t_hold_array;
    results_all{i}.relax = relax_results;
    results_all{i}.recrys = recrys_results;
    results_all{i}.cond = cond_results;
    results_all{i}.thermal = T_profile;
    
    figure('Name', sprintf('T = %.0f C - Complete Analysis', T_target));
    
    subplot(2, 3, 1);
    plot(T_profile.t_total/60, T_profile.T_total, 'b-', 'LineWidth', 2);
    xlabel('Time [min]'); ylabel('Temperature [C]');
    title('Thermal Profile');
    grid on;
    
    subplot(2, 3, 2);
    plot(relax_results.t_array/60, relax_results.relax_rate, 'r-', 'LineWidth', 2);
    xlabel('Time [min]'); ylabel('Relaxation Rate [%]');
    title('Stress Relaxation');
    grid on; axis([0 max(relax_results.t_array)/60 0 100]);
    
    subplot(2, 3, 3);
    plot(recrys_results.t_array/60, recrys_results.X_recrys, 'g-', 'LineWidth', 2);
    xlabel('Time [min]'); ylabel('Recryst. Fraction X [-]');
    title('Recrystallization Kinetics');
    grid on; axis([0 max(recrys_results.t_array)/60 0 1.1]);
    
    subplot(2, 3, 4);
    plot(recrys_results.t_array/60, recrys_results.d_grain_um, 'b-', 'LineWidth', 2);
    xlabel('Time [min]'); ylabel('Grain Diameter [um]');
    title('Grain Size Evolution');
    grid on;
    
    subplot(2, 3, 5);
    plot(cond_results.t_array/60, cond_results.sigma_t_IACS, 'm-', 'LineWidth', 2);
    xlabel('Time [min]'); ylabel('Conductivity [% IACS]');
    title('Conductivity Recovery');
    grid on;
    
    subplot(2, 3, 6);
    plot(recrys_results.t_array/60, recrys_results.HV_pred, 'c-', 'LineWidth', 2);
    xlabel('Time [min]'); ylabel('Hardness [HV]');
    title('Hall-Petch Hardness');
    grid on;
    
    sgtitle(sprintf('Complete Multi-Physics Analysis at %.0f C', T_target));
    
end

figure('Name', 'Temperature Comparison');

for i = 1:n_temps
    T_comp(i) = results_all{i}.T_target;
    HV_final(i) = results_all{i}.recrys.HV_pred(end);
    sigma_final(i) = results_all{i}.cond.sigma_t(end) / 1e6;
    X_final(i) = results_all{i}.recrys.X_recrys(end);
    d_final(i) = results_all{i}.recrys.d_grain(end) * 1e6;
    relax_rate_final(i) = results_all{i}.relax.relax_rate(end);
    IACS_final(i) = results_all{i}.cond.sigma_t_IACS(end);
end

subplot(2, 3, 1);
plot(T_comp, HV_final, 'b-o', 'LineWidth', 2, 'MarkerSize', 8);
xlabel('Annealing Temperature [C]');
ylabel('Final Hardness [HV]');
title('Hardness vs Temperature');
grid on;

subplot(2, 3, 2);
plot(T_comp, sigma_final, 'r-o', 'LineWidth', 2, 'MarkerSize', 8);
xlabel('Annealing Temperature [C]');
ylabel('Conductivity [10^6 S/m]');
title('Conductivity vs Temperature');
grid on;

subplot(2, 3, 3);
plot(T_comp, IACS_final, 'g-o', 'LineWidth', 2, 'MarkerSize', 8);
xlabel('Annealing Temperature [C]');
ylabel('Conductivity [% IACS]');
title('Conductivity (IACS) vs Temperature');
grid on;

subplot(2, 3, 4);
plot(T_comp, X_final*100, 'm-o', 'LineWidth', 2, 'MarkerSize', 8);
xlabel('Annealing Temperature [C]');
ylabel('Recrystallization [%]');
title('Recrystallization Fraction vs Temperature');
grid on;

subplot(2, 3, 5);
plot(T_comp, d_final, 'c-o', 'LineWidth', 2, 'MarkerSize', 8);
xlabel('Annealing Temperature [C]');
ylabel('Grain Diameter [um]');
title('Grain Size vs Temperature');
grid on;

subplot(2, 3, 6);
plot(T_comp, relax_rate_final, 'y-o', 'LineWidth', 2, 'MarkerSize', 8);
xlabel('Annealing Temperature [C]');
ylabel('Relaxation Rate [%]');
title('Stress Relaxation vs Temperature');
grid on; axis([min(T_comp)-50 max(T_comp)+50 0 105]);

sgtitle('Multi-Temperature Comparison');

fprintf('\n\n');
fprintf('\n');
fprintf('========================================================================\n');
fprintf('                    OPTIMIZATION ANALYSIS RESULTS                       \n');
fprintf('========================================================================\n\n');

fprintf('%-15s | %-10s | %-12s | %-12s | %-12s | %-12s\n', ...
    'Temperature', 'Hardness', 'Conductivity', 'IACS', 'Grain Size', 'Relax %%');
fprintf('%-15s | %-10s | %-12s | %-12s | %-12s | %-12s\n', ...
    '[C]', '[HV]', '[10^6 S/m]', '[%% IACS]', '[um]', '[%%]');
fprintf('------------------------------------------------------------------------\n');

for i = 1:n_temps
    fprintf('%-15.0f | %-10.2f | %-12.2f | %-12.2f | %-12.2f | %-12.2f\n', ...
        T_comp(i), HV_final(i), sigma_final(i), IACS_final(i), d_final(i), relax_rate_final(i));
end

fprintf('\n========================================================================\n');
fprintf('                         SUMMARY & RECOMMENDATIONS                      \n');
fprintf('========================================================================\n\n');

HV_norm = (HV_final - min(HV_final)) / (max(HV_final) - min(HV_final));
sigma_norm = (sigma_final - min(sigma_final)) / (max(sigma_final) - min(sigma_final));
relax_norm = (relax_rate_final / 100);

weights = [0.4, 0.4, 0.2];
objective = weights(1) * sigma_norm + weights(2) * (1 - HV_norm) + weights(3) * relax_norm;

[~, idx_optimal] = max(objective);
T_optimal = T_comp(idx_optimal);

fprintf('Optimal Annealing Temperature (Multi-Objective): %.0f C\n\n', T_optimal);
fprintf('Performance at %.0f C:\n', T_optimal);
fprintf('  * Conductivity: %.2f x 10^6 S/m (%.1f %% IACS)\n', ...
    sigma_final(idx_optimal), IACS_final(idx_optimal));
fprintf('  * Hardness: %.2f HV\n', HV_final(idx_optimal));
fprintf('  * Grain Size: %.2f um\n', d_final(idx_optimal));
fprintf('  * Recrystallization Degree: %.1f %%\n', X_final(idx_optimal)*100);
fprintf('  * Stress Relaxation: %.1f %%\n', relax_rate_final(idx_optimal));

fprintf('\n========================================================================\n\n');

save('COMSOL_Annealing_Results.mat', 'results_all', 'thermal_profiles', ...
    'mat', 'T_comp', 'HV_final', 'sigma_final', 'IACS_final', 'd_final', ...
    'X_final', 'relax_rate_final', 'T_optimal');

fprintf('Results saved to: COMSOL_Annealing_Results.mat\n\n');

disp('Simulation Complete!');
