% LIBquiv function defining the model parameters for the Enertech 20 Ah cell. 

% Cell name: Enertech
% Product name: SPB58253172P2
% Nominal capacity: 20 Ah
% Nominal voltage: 3.75 V
% Negative electrode material: Graphite
% Positive electrode material: Lithium nickel manganese cobalt oxide (NMC) and lithium manganese oxide (LMO) blend
% Discharge cut-off voltage: 3.0 V
% Charge cut-off voltage: 4.2 V
% Cell format: Pouch cell

% The parameterization process is described in the following publication: 
% J. A. Braun, R. Behmann, D. Schmider, W. G. Bessler, "State of charge and state of health diagnosis of batteries with voltage-controlled models", J. Power Sources 544 (2022), 231828. https://doi.org/10.1016/j.jpowsour.2022.231828.

% The OCV curve is from the corresponding Zenodo repository:
% J. A. Braun, R. Behmann, D. Schmider, W. G. Bessler, "Code and measurement data – State of charge and state of health diagnosis of batteries with voltage-controlled models", Zenodo (2022), https://doi.org/10.5281/zenodo.6817725.


function LIB = Enertech_SPB58253172P2_20Ah()
% instantiate virtual battery object
LIB = LIBquiv();

% Solver settings 
% ------------------------------------------------------------------------- 
LIB.solverType = 1; 
LIB.toleranceRel = 1e-3; 
LIB.toleranceAbs = 1e-3;

% Electrical model parameters
% -------------------------------------------------------------------------
LIB.C_N = 19.96*3600; % [As] nominal capacity
LIB.R_s = @(T,X_NE,X_PE,I) 1.0e-3; % [Ohm] serial resistance
    
% RC-Element 1: Negative electrode (NE)
LIB.C_NE = 10.536; % [F] Capacitance of RC-Element 1 (NE)
LIB.R_NE = @(T,X_NE,X_PE,I) 4.6667e-5 * abs(I) + 1.7667e-3; % [Ohm] Resistance of RC-Element 1 (NE)

% RC-Element 2: Positve electrode (PE)
LIB.C_PE = 0; % [F] Capacitance of RC-Element 2 (PE)
LIB.R_PE = @(T,X_NE,X_PE,I) 0; % [Ohm] Resistance of RC-Element 2 (PE)

% RC-Element 3: additional RC-Element (if needed)
LIB.C_3 = 0; % [F] Capacitance of RC-Element 3
LIB.R_3 = @(T,X_NE,X_PE,I) 0; % [Ohm] Resistance of RC-Element 3

% Thermal model parameters
% -------------------------------------------------------------------------
LIB.thermalModel = 0; % Switch on (1) of off (0) thermal model. If off (0), then T_ambient is used as cell temperature.
LIB.T_ambient = 293.15; % [K] Ambient temperature

% Hysteresis model parameters
% -------------------------------------------------------------------------
LIB.hysteresisModel = 0; % Type of hysteresis model. 0 = off, 1 = instantaneous hysteresis based on tanh, 2 = Plett one-state hysteresis model

% Bulk diffusion model
% ------------------------------------------------------------------
LIB.diffusionModel = 3; % Type of diffusion model. 0: No diffusion, 1: Diffusion at NE, 2: Diffusion at PE, 3: Diffusion at NE and PE
LIB.f_shell = 0.2; % [] Fraction of surface capacity in total capacity
LIB.D = 600; % [A] Bulk diffusion coefficient

% Open-circuit voltage curve
% ------------------------------------------------------------------
LIB.importFullCellOCVFromCSV("OCV_vs_SOC_curve.csv");

end