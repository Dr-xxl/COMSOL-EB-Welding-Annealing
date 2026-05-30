%% ========================================================================
% MATERIAL PARAMETERS FOR OXYGEN-FREE COPPER (OFP)
% Electron Beam Welding + Vacuum Annealing Analysis
% =========================================================================
% Author: COMSOL Simulation Framework
% Purpose: Define all material properties, thermal, mechanical, and
%          electrical properties for OFP copper across temperature range
% =========================================================================

function mat = material_parameters()
    
    % =====================================================================
    % 1. BASIC PROPERTIES (Constant or Weakly T-Dependent)
    % =====================================================================
    mat.rho = 8960;              % Density [kg/m³]
    mat.T_ref = 298.15;          % Reference temperature [K] (25°C)
    mat.R_gas = 8.314;           % Universal gas constant [J/(mol·K)]
    
    % =====================================================================
    % 2. THERMAL PROPERTIES (Temperature Functions)
    % =====================================================================
    
    % Specific Heat [J/(kg·K)] - Linear interpolation
    % At 25°C: 385 J/(kg·K), At 600°C: 450 J/(kg·K)
    mat.cp_coeffs = [0.108, 385];  % cp(T) = 0.108*(T-25) + 385 [J/(kg·K)]
    
    % Thermal Conductivity [W/(m·K)] - Linear decrease with temperature
    % At 25°C: 400 W/(m·K), At 600°C: 360 W/(m·K)
    mat.k_coeffs = [-0.067, 400];   % k(T) = -0.067*(T-25) + 400 [W/(m·K)]
    
    % Specific heat function
    mat.cp = @(T_celsius) 385 + 0.108 * (T_celsius - 25);
    
    % Thermal conductivity function
    mat.k_thermal = @(T_celsius) max(360, 400 - 0.067 * (T_celsius - 25));
    
    % Thermal diffusivity [m²/s]
    mat.alpha_thermal = @(T_celsius) mat.k_thermal(T_celsius) / (mat.rho * mat.cp(T_celsius));
    
    % =====================================================================
    % 3. MECHANICAL PROPERTIES
    % =====================================================================
    
    % Young's Modulus [GPa] - Decreases with temperature
    % At 25°C: 130 GPa, At 600°C: 110 GPa
    mat.E = @(T_celsius) 130 - 0.033 * (T_celsius);  % [GPa]
    
    % Poisson's ratio (nearly constant for copper)
    mat.nu = 0.34;
    
    % Linear thermal expansion coefficient [1/K]
    mat.alpha_th = 1.65e-5;
    
    % =====================================================================
    % 4. ELECTRICAL PROPERTIES
    % =====================================================================
    
    % Electrical conductivity [S/m]
    % As-welded (initial state)
    mat.sigma_as_welded = 56.60e6;      % [S/m]
    
    % Fully annealed state (reference for recovery)
    mat.sigma_fully_annealed = 59.7e6;  % [S/m]
    
    % Conductivity at different annealing temperatures (experimental data)
    mat.sigma_exp = struct(...
        'as_welded', 56.60e6, ...
        'T350', 56.76e6, ...
        'T500', 55.82e6, ...
        'T650', 57.28e6, ...
        'T800', 58.5e6);
    
    % =====================================================================
    % 5. CREEP & STRESS RELAXATION PARAMETERS (Norton Law)
    % =========================================================================
    % Stress relaxation: σ(T,t) = σ₀ exp(-t/τ(T))
    % where τ(T) = τ₀ exp(Q_relax/RT)
    
    mat.creep.Q_relax = 120e3;         % Activation energy [J/mol]
    mat.creep.tau0 = 1.0;              % Reference time constant [s] at T_ref
    mat.creep.n_norton = 2.0;          % Norton exponent (for ε̇ = K σⁿ)
    
    % Stress relaxation time constant function [s]
    mat.tau_relax = @(T_K) mat.creep.tau0 * exp(mat.creep.Q_relax / (mat.R_gas * T_K));
    
    % Stress relaxation rate function
    % RelaxationRate(T,t) = [1 - exp(-t/τ(T))] × 100 [%]
    mat.stress_relax_rate = @(T_K, t) (1 - exp(-t / mat.tau_relax(T_K))) * 100;
    
    % =====================================================================
    % 6. RECRYSTALLIZATION PARAMETERS (JMAK Model)
    % =========================================================================
    % JMAK equation: X(T,t) = 1 - exp[-K(T)·tⁿ]
    % where K(T) = K₀ exp(-Q_recrys/RT), n = Avrami exponent
    
    mat.recrys.Q = 200e3;              % Activation energy [J/mol]
    mat.recrys.K0 = 1.0e-6;            % Pre-exponential factor [1/sⁿ]
    mat.recrys.n_avrami = 2.5;         % Avrami exponent (typical 2-4)
    mat.recrys.T_rc = 400 + 273.15;    % Recrystallization temperature [K]
    
    % Recrystallization rate constant function [1/sⁿ]
    mat.K_recrys = @(T_K) mat.recrys.K0 * exp(-mat.recrys.Q / (mat.R_gas * T_K));
    
    % Recrystallization fraction function [dimensionless, 0-1]
    mat.X_recrys = @(T_K, t) 1 - exp(-mat.K_recrys(T_K) .* t.^mat.recrys.n_avrami);
    
    % =====================================================================
    % 7. GRAIN SIZE EVOLUTION
    % =========================================================================
    % Hall-Petch relation: HV = HV₀ + k_H / √d
    % Grain diameter evolution: d(T,t) = d₀ + β·X(T,t)·(d_recrys - d₀)
    
    mat.grain.d_as_welded = 44.9e-6;   % Initial grain diameter [m] (mixed: 63.5 + 13.3 μm)
    mat.grain.d_large_frac = 0.6;      % Fraction of large grains
    mat.grain.d_small_frac = 0.4;      % Fraction of small grains
    mat.grain.d_large = 63.5e-6;       % Large grain diameter [m]
    mat.grain.d_small = 13.3e-6;       % Small grain diameter [m]
    
    % Recrystallized grain size (typically finer than as-welded)
    mat.grain.d_recrys_weld = 50e-6;   % Recrystallized grain diameter [m]
    
    % Grain growth coefficient (0-1, typically 0.3-0.5)
    mat.grain.beta_growth = 0.7;
    
    % Grain size as function of recrystallization fraction
    mat.d_grain = @(d0, d_rc, X) d0 + (d_rc - d0) .* X;
    
    % =====================================================================
    % 8. HARDNESS PREDICTION (Hall-Petch Relation)
    % =========================================================================
    % HV = HV_matrix + k_H / √d
    
    mat.hardness.HV_matrix = 40;       % Matrix hardness [HV] (base value)
    mat.hardness.k_H = 0.15;           % Hall-Petch coefficient [HV·μm^0.5]
    
    % Hardness as function of grain diameter [μm]
    mat.HV_hallpetch = @(d_um) mat.hardness.HV_matrix + ...
        mat.hardness.k_H / sqrt(d_um);
    
    % =====================================================================
    % 9. DISLOCATION DENSITY & CONDUCTIVITY RECOVERY
    % =========================================================================
    % Dislocation density decay: ρ_dis(T,t) = ρ₀ exp(-t/τ_dis(T))
    % Conductivity impact: σ = σ₀ / [1 + A·ρ_defect(T)]
    
    mat.dislocation.rho0 = 1.0e14;     % Initial dislocation density [m⁻²]
    mat.dislocation.Q_dis = 150e3;     % Activation energy [J/mol]
    mat.dislocation.tau0_dis = 0.1;    % Reference time constant [s]
    
    % Dislocation decay time constant function
    mat.tau_dislocation = @(T_K) mat.dislocation.tau0_dis * ...
        exp(mat.dislocation.Q_dis / (mat.R_gas * T_K));
    
    % Dislocation density function [m⁻²]
    mat.rho_dis = @(T_K, t) mat.dislocation.rho0 * ...
        exp(-t / mat.tau_dislocation(T_K));
    
    % Defect resistivity coefficient [Ω·m per unit dislocation density]
    mat.A_defect = 1.0e-23;            % Typical value for copper
    
    % =====================================================================
    % 10. ELECTRICAL CONDUCTIVITY RECOVERY (Matthiessen Rule)
    % =========================================================================
    % σ_total(T) = σ_annealed·X + σ_as_welded·(1-X) + corrections
    % where X = recrystallization fraction
    
    mat.conductivity.sigma_annealed = mat.sigma_fully_annealed;
    mat.conductivity.sigma_welded = mat.sigma_as_welded;
    
    % =====================================================================
    % 11. EXPERIMENTAL DATA FOR MODEL VALIDATION
    % =========================================================================
    
    % Initial state (as-welded, sample 1#)
    mat.exp_data.as_welded = struct(...
        'sigma_weld', 56.60e6, ...
        'HV_weld', 44.8, ...
        'd_weld', 44.9e-6, ...
        'Rm', 215e6, ...
        'A_percent', 12);
    
    % After 350°C annealing (sample 5#)
    mat.exp_data.annealed_350C = struct(...
        'sigma_weld', 56.76e6, ...
        'HV_weld', 47.5, ...
        'd_weld', 44.9e-6, ...
        'Rm', 221e6, ...
        'A_percent', 32.5);
    
    % After 500°C annealing (sample 4#)
    mat.exp_data.annealed_500C = struct(...
        'sigma_weld', 55.82e6, ...
        'HV_weld', 44.8, ...
        'd_weld', 63.5e-6, ...
        'Rm', 218.5e6, ...
        'A_percent', 85);
    
    % After 650°C annealing (sample 6#)
    mat.exp_data.annealed_650C = struct(...
        'sigma_weld', 57.28e6, ...
        'HV_weld', 64.0, ...
        'd_weld', 53.4e-6, ...
        'Rm', 214e6, ...
        'A_percent', 49);
    
    % After 800°C annealing (sample 4#)
    mat.exp_data.annealed_800C = struct(...
        'sigma_weld', 58.5e6, ...
        'HV_weld', 75.7, ...
        'd_weld', 70e-6, ...
        'Rm', 211.5e6, ...
        'A_percent', 100);
    
    % =====================================================================
    % 12. ANNEALING SCHEDULE PARAMETERS
    % =========================================================================
    
    % Heating ramp
    mat.annealing.heating_rate = 100/60;  % 100°C in 100 min = 1°C/min [°C/s]
    mat.annealing.heating_rate_Ks = mat.annealing.heating_rate / 60;
    
    % Hold times
    mat.annealing.hold_time_sec = 200 * 60;   % 200 minutes [s]
    
    % Cooling (to 200°C)
    mat.annealing.cooling_time_sec = 200 * 60; % ~200 min [s]
    mat.annealing.cooling_rate = 1.0 / 60;     % [°C/s] (approximate)
    
    % Final cooling (200°C to 30°C with N₂)
    mat.annealing.final_cool_time = 30 * 60;   % 30 min [s]
    mat.annealing.final_cool_rate = 170 / (30*60); % [°C/s]
    
    % Temperature set-points
    mat.annealing.T_setpoints = [350, 500, 650, 800]; % [°C]
    mat.annealing.T_ambient = 25;  % [°C]
    
    % =====================================================================
    % 13. ELECTRON BEAM WELDING PARAMETERS
    % =========================================================================
    
    mat.ebw.accelerating_voltage = 60e3;  % [V]
    mat.ebw.beam_current = 30e-3;         % [A]
    mat.ebw.welding_speed = 9e-3;         % [m/s]
    mat.ebw.beam_power = mat.ebw.accelerating_voltage * ...
                         mat.ebw.beam_current; % [W]
    
    % Gaussian heat source parameters
    mat.ebw.weld_width = 3.3e-3;          % [m]
    mat.ebw.weld_depth = 2.5e-3;          % [m] (estimated)
    mat.ebw.heat_source_efficiency = 0.85; % Heat absorption efficiency
    
    % =====================================================================
    % 14. DISPLAY MATERIAL SUMMARY
    % =====================================================================
    disp('========================================');
    disp('Material Parameters Loaded Successfully');
    disp('========================================');
    disp(sprintf('Weld Width: %.2f mm', mat.ebw.weld_width*1000));
    disp(sprintf('EB Power: %.1f kW', mat.ebw.beam_power/1000));
    disp(sprintf('As-Welded Conductivity: %.2e S/m', mat.sigma_as_welded));
    disp(sprintf('Recrystallization Q: %.0f kJ/mol', mat.recrys.Q/1000));
    disp(sprintf('Creep Q: %.0f kJ/mol', mat.creep.Q_relax/1000));
    disp('========================================');
    
end
