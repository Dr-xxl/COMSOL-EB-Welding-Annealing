%% ========================================================================
% ANNEALING THERMAL PROFILE SIMULATION
% Temperature-Time Curve During Vacuum Annealing Cycle
% =========================================================================

function [T_profile, t_total] = annealing_thermal_profile(T_target_celsius, mat)
    
    fprintf('\n==== ANNEALING THERMAL PROFILE ====\n');
    fprintf('Target temperature: %.0f C\n', T_target_celsius);
    
    T_ambient = mat.annealing.T_ambient;
    heating_rate = mat.annealing.heating_rate;
    heating_rate_s = heating_rate / 60;
    
    t_heat = (T_target_celsius - T_ambient) / heating_rate_s;
    fprintf('\nPhase 1 - Heating:\n');
    fprintf('  Heating rate: %.2f C/min\n', heating_rate);
    fprintf('  Heating time: %.1f s (%.1f min)\n', t_heat, t_heat/60);
    
    n_heat_points = max(100, round(t_heat / 10));
    t_heat_array = linspace(0, t_heat, n_heat_points);
    T_heat_array = T_ambient + (T_target_celsius - T_ambient) * ...
        (1 - exp(-t_heat_array / (t_heat/3)));
    
    hold_time = mat.annealing.hold_time_sec;
    fprintf('\nPhase 2 - Holding:\n');
    fprintf('  Hold temperature: %.0f C\n', T_target_celsius);
    fprintf('  Hold time: %.1f s (%.1f min)\n', hold_time, hold_time/60);
    
    n_hold_points = max(100, round(hold_time / 10));
    t_hold_array = linspace(t_heat, t_heat + hold_time, n_hold_points);
    T_hold_array = ones(size(t_hold_array)) * T_target_celsius;
    
    cooling_rate = mat.annealing.cooling_rate;
    T_200C = 200;
    t_cool_to_200 = (T_target_celsius - T_200C) / cooling_rate;
    
    fprintf('\nPhase 3 - Cooling (to 200C):\n');
    fprintf('  Cooling rate: %.3f C/s (%.1f C/min)\n', cooling_rate, cooling_rate*60);
    fprintf('  Cooling time: %.1f s (%.1f min)\n', t_cool_to_200, t_cool_to_200/60);
    
    n_cool_points = max(100, round(t_cool_to_200 / 10));
    t_cool_array = linspace(t_heat + hold_time, ...
        t_heat + hold_time + t_cool_to_200, n_cool_points);
    T_cool_array = T_target_celsius - cooling_rate * ...
        (t_cool_array - (t_heat + hold_time));
    
    final_cool_rate = mat.annealing.final_cool_rate;
    t_final_cool = (T_200C - T_ambient) / final_cool_rate;
    
    fprintf('\nPhase 4 - N2 Cooling (to room temp):\n');
    fprintf('  Final cooling rate: %.3f C/s (%.1f C/min)\n', ...
        final_cool_rate, final_cool_rate*60);
    fprintf('  Final cooling time: %.1f s (%.1f min)\n', t_final_cool, t_final_cool/60);
    
    n_final_cool_points = max(50, round(t_final_cool / 10));
    t_final_cool_array = linspace(t_heat + hold_time + t_cool_to_200, ...
        t_heat + hold_time + t_cool_to_200 + t_final_cool, n_final_cool_points);
    T_final_cool_array = T_200C - final_cool_rate * ...
        (t_final_cool_array - (t_heat + hold_time + t_cool_to_200));
    
    t_total = t_heat + hold_time + t_cool_to_200 + t_final_cool;
    
    T_profile.t_total = cat(2, t_heat_array, t_hold_array(2:end), ...
        t_cool_array(2:end), t_final_cool_array(2:end));
    T_profile.T_total = cat(2, T_heat_array, T_hold_array(2:end), ...
        T_cool_array(2:end), T_final_cool_array(2:end));
    
    T_profile.t_heat = t_heat_array;
    T_profile.T_heat = T_heat_array;
    T_profile.t_hold = t_hold_array;
    T_profile.T_hold = T_hold_array;
    T_profile.t_cool = t_cool_array;
    T_profile.T_cool = T_cool_array;
    T_profile.t_final_cool = t_final_cool_array;
    T_profile.T_final_cool = T_final_cool_array;
    
    T_profile.T_target = T_target_celsius;
    T_profile.t_heat_total = t_heat;
    T_profile.t_hold_total = hold_time;
    T_profile.t_cool_total = t_cool_to_200;
    T_profile.t_final_cool_total = t_final_cool;
    T_profile.t_total_process = t_total;
    
    fprintf('\n>>> TOTAL ANNEALING TIME: %.1f s (%.1f min, %.2f hours) <<<\n', ...
        t_total, t_total/60, t_total/3600);
    
end
