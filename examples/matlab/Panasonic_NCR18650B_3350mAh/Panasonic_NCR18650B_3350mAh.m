% LIBquiv function defining the model parameters for the Panasonic 3.35 Ah cell. 

% Producer: Panasonic
% Model name: NCR 18650B
% Nominal capacity: 3.35 Ah
% Nominal voltage: 3.6 V
% Negative electrode material: Graphite
% Positive electrode material: Lithium nickel cobalt aluminum oxide (NCA)  
% Discharge cut-off voltage: 2.5 V
% Charge cut-off voltage: 4.2 V
% Cell format: Cyclindrical cell

% The parameterization process is described in the following publication: 
% Patricia O. Mmeka, Matthieu Dubarry, and Wolfgang G. Bessler (2025), "Physics-Informed Aging-Sensitive Equivalent Circuit Model for Predicting the Knee in Lithium-Ion Batteries", Journal of the Electrochemical Society 172, 080538, https://doi.org/10.1149/1945-7111/adf9cb
% Half-cell potential curves and and resistances were taken from: 
% Arnauld Devie and Matthieu Dubarry (2016), "Durability and reliability of electric vehicle batteries under electric utility grid operations: I. Cell-to-cell variations and preliminary testing", Batteries 2, 28, https://doi.org/10.3390/batteries2030028

function cell = Panasonic_NCR18650B_3350mAh()

% -------------------------------------------------------------------------
% create virtual battery object and ON the aging model
% -------------------------------------------------------------------------
cell = LIBquiv;
cell.agingModel=1;

% Set the model parameters
% -------------------------------------------------------------------------   
cell.thermalModel = 0; % Switch on (1) of off (0) thermal model. If off (0), then T_ambient is used as cell temperature.
cell.T_ambient = 293.15; % [K] Ambient temperature
cell.diffusionModel = 0; % Type of diffusion model. 0: No diffusion, 1: Diffusion at NE, 2: Diffusion at PE, 3: Diffusion at NE and PE    
cell.hysteresisModel = 0; % Type of hysteresis model. 0 = off, 1 = instantaneous hysteresis based on tanh, 2 = Plett one-state hysteresis model

% Thermodynamic materials parameters 
% -------------------------------------------------------------------------
cell.importHalfCellThermodynamics("Graphite_Devie2016_x_dH_dS.dat","NCA_Devie2016_x_dH_dS.dat"); 

% Initial electrode capacities, calculated from electrode balances of fresh cell
LR = 1.04; % alawa "loading ratio" = C_NE/C_PE
OFS = 2; % alawa "offset" (percent of PE)
dX_PE_alawa = 0.7710;  % stoichiometry ranges of alawa data
dX_NE_alawa = 0.9600;
X0_PE_alawa = 0.95;
X0_NE_alawa = 0.01;
cell.aging_C0_PE = 3.35/dX_PE_alawa/(1-OFS/100)*3600/0.973*1.0275;         % [As] Initial capacity of positive electrode
cell.aging_C0_NE = cell.aging_C0_PE*LR*dX_PE_alawa/dX_NE_alawa;           % [As] Initial capacity of negative electrode

% Initial capacities of degradation modes
cell.aging_Q0_LLI_PE = 0;            % [As] Initial capacity of LLI at PE
cell.aging_Q0_SEI_NE = cell.aging_C0_PE*dX_PE_alawa*OFS/100;            % [As] Initial capacity of SEI at NE
cell.aging_Q0_LLI_NE = cell.aging_Q0_SEI_NE;            % [As] Initial capacity of LLI at NE
cell.aging_Q0_PLA_NE = 0;            % [As] Initial capacity of Plating at PE
cell.aging_Q0_LAM_PE = 0;            % [As] Initial capacity of LAM at PE
cell.aging_Q0_LAM_NE = 0;            % [As] Initial capacity of LAM at NE
cell.aging_X_LAM_PE = 0;             % Li stoichiometry in LAM at PE
cell.aging_X_LAM_NE = 0;  % Li stoichiometry in LAM at NE
cell.aging_X0_PE = X0_PE_alawa; % [] Lithium stoichiometry of pristine PE material
cell.aging_X0_NE = X0_NE_alawa;  % [] Lithium stoichiometry of pristine NE material
cell.X_NE_min = X0_NE_alawa; % [] Stoichiometry of NE where SOC = 0 %
cell.X_NE_max = X0_NE_alawa+dX_NE_alawa; % [] Stoichiometry of NE where SOC = 100 %
cell.X_PE_min = X0_PE_alawa-dX_PE_alawa; % [] Stoichiometry of PE where SOC = 100 %
cell.X_PE_max = X0_PE_alawa;  % [] Stoichiometry of PE where SOC = 0 %


% Cell cut-off voltages 
cell.aging_V_max = 4.2;             % [V] charge cut-off voltage
cell.aging_V_min = 2.5;             % [V] discharge cut-off voltage


% -------------------------------------------------------------------------
% Resistances and capacitances of circuit elements
% -------------------------------------------------------------------------

% Initialize class in order to assess CN. This is needed because the
% resistance tables are given as function of C-rate, not as
% function of absolute current.
cell.init(0.5);
CN = cell.C_N;

% fetch resistances (NE,s (seperator), PE) 
load('Resistances__Devie2016.mat'); % stiochiometric- and current-dependent resistance were gotten from alawa

% RC-Element 1: Negative electrode
cell.C_NE = 949.28;  % [F] Capacity of single cell for RC1
cell.R_NE = @(T,X_NE,X_PE,I) 0.5/(CN/3600)*interpolateR(RNEAlawa,-I*3600/CN,max(0,min(X_NE,1))*100);   % [ohm] Anode resistance  

% RC-Element 2: Positive electrode
cell.C_PE = 3576.07;   % [F] Capacity of single cell for RC2
cell.R_PE = @(T,X_NE,X_PE,I) 0.5/(CN/3600)*interpolateR(RPEAlawa,-I*3600/CN,max(0,min(X_PE,1))*100);      % [ohm] Cathode resistance (discharge)

% Serial R-Element (Rs)
cell.R_s = @(T,X_NE,X_PE,I) 1/(CN/3600)*interpolateR(RsAlawa,max(-4,min(4,-I*3600/CN)),0)+0.5/(CN/3600)*interpolateR(RNEAlawa,-I*3600/CN,max(0,min(X_NE,1))*100)+0.5/(CN/3600)*interpolateR(RPEAlawa,-I*3600/CN,max(0,min(X_PE,1))*100);   % [ohm] Serial resistance



%------------------------------------------------------------------
% Aging kinetics
%------------------------------------------------------------------

% Molar volume of AM (cycle aging driving factor)
% Molar volumes of AM increment during cycling (Schmider 10.11.2022), % Here are the polynomials in text form, and they are also attached as a .mat file. They represent the relative volume V/V?, meaning that to obtain the actual molar volume, you need to multiply by the molar volume at x = 1 for NCA, and by the molar volume at x = 0 for Graphite.
% Can be evaluated using y = polyval(p, x)
% Relative molar volumes of AM
vRel_NCA_Coeff =  [-32.9124670292972, 164.034122838353, -346.243102861452, 402.199791697668, -279.198026321213, 117.139029663712, -28.1019548541470, 3.06011969427768, 0.0748644428734603, 0.947622729224261];
vRel_C6_Coeff =  [-0.570474317499545, -19.1220232496479, 80.3500522207527, -126.491321956319, 95.9539905660636, -34.8304071844916, 4.74833875007453, -0.104781310349451, 0.180994823054113, 1];

% polynomials for the derivative of molar volumes
ddX_vRel_C6_Coeff = (length(vRel_C6_Coeff)-1:-1:1).*vRel_C6_Coeff(1:(end-1));  % differentiate
ddX_vRel_NCA_Coeff = (length(vRel_NCA_Coeff)-1:-1:1).*vRel_NCA_Coeff(1:(end-1)); % differentiate

% SEI formation at the NE
Ea_SEI = 55500; % J/mol activation energy of aging reaction 
Tref = 298.15; % [K] Ambient temperature
R = 8.314; % [J/(mol.K)] Gas constant
F = 96485; % [C/mol] Faraday constant
k_cal_SEI =  0.0419625; % [(A^2).s] Calendar SEI aging constant
k_cyc_SEI = 0.470222457210748; % [As] Cycle SEI aging constant
cell.aging_I_SEI_NE = @(I,T,V_NE,X_NE,Q_LLI_NE,Q_LAM_NE,Q_SEI_NE) (exp(-Ea_SEI/R*(1./T-1/Tref))) ./ (max(Q_SEI_NE,1e-3)).* (( k_cal_SEI.*exp(-0.5*F/R./T.*V_NE) ) + (k_cyc_SEI*abs(I.*polyval(ddX_vRel_C6_Coeff,X_NE))).* (cell.aging_C0_NE-Q_LAM_NE)/cell.aging_C0_NE); % for aging parameterization

% Plating at the NE
k_PLA =  0.000232859595117188; % [A] plating aging constant
cell.aging_I_PLA_NE = @(I,T,V_NE,X_NE,Q_LLI_NE,Q_LAM_NE) k_PLA*max(0,exp(-0.5*F/R./T.*(V_NE-0.00))-exp(0.5*F/R./T.*(V_NE-0.00)) ).* (cell.aging_C0_NE-Q_LAM_NE)/cell.aging_C0_NE;

% LAM at PE
gamma_PE = -3.1844505;
k_cal_LAM_PE = 1.1525690494e-11; % [A] Calendar rate coefficient for LAM at PE
k_cyc_LAM_PE =   0.00272698288891875; % [-] Cycle rate coefficient for LAM at PE
cell.aging_I_LAM_PE = @(I,T,V_PE,X_PE,Q_LAM_PE) ( (k_cal_LAM_PE .* exp(gamma_PE.*(V_PE))))+ (k_cyc_LAM_PE*abs(I.*polyval(ddX_vRel_NCA_Coeff,X_PE))); % for aging parameterization

% LAM at NE 
gamma_NE = -53.787745; 
k_cal_LAM_NE = 0; % [-] Calendar rate coefficient for LAM at NE
k_cyc_LAM_NE =   0.000387;  % [-] Cycle rate coefficient for LAM at NE
cell.aging_I_LAM_NE = @(I,T,V_NE,X_NE,Q_LAM_NE,Q_LLI_NE) k_cal_LAM_NE.*exp(gamma_NE.*V_NE) + k_cyc_LAM_NE*abs(I.*polyval(ddX_vRel_C6_Coeff,X_NE));

% Resistance increase. R1 = NE, R2 = PE.
R_SEI = 0.66; % [Ohms] SEI resistances
R_NE_0 = 0.018236; % [Ohms] initial resistance at NE
cell.aging_f_R_NE = @(R_NE, Q_LLI_PE, Q_LLI_NE, Q_LAM_PE, Q_LAM_NE, C0_PE, C0_NE, Q_SEI_NE, Q_PLA_NE) ((1./(1-(Q_LAM_NE./C0_NE))) + R_SEI*(Q_SEI_NE-cell.aging_Q0_SEI_NE+Q_PLA_NE)./(R_NE_0.*C0_NE));  % factor [] for resistance
cell.aging_f_R_PE = @(R_PE, Q_LLI_PE, Q_LLI_NE, Q_LAM_PE, Q_LAM_NE, C0_PE, C0_NE) (1./(1-((Q_LAM_PE)./C0_PE)));  % factor [] for resistance


%------------------------------------------------------------------
% Solver parameters
%------------------------------------------------------------------
cell.toleranceRel = 1e-8;    % absolute tolerance
cell.toleranceAbs = 1e-8;    % relative tolerance

end


% this function interpolates the 2D matrix of R as function of I, SOC 
function value = interpolateR(R,I,SOC)
    nY = max(0,min(SOC/100*1000,1000))+1; % assume SOC = 0...1 in increments of 0.001
    nX = ((I+4)*250)+1; % assume I = -4...4 in increments of 0.004

    fnY = floor(nY);
    fnX = floor(nX);
    maxX = 2000;
    maxY = 1000;
    fnX(fnX > maxX) = maxX;
    fnX(fnX < 1) = 1;
    fnY(fnY > maxY) = maxY;
    fnY(fnY < 1) = 1;

    idx1 = sub2ind(size(R),fnY,fnX);
    idx2 = sub2ind(size(R),fnY,fnX+1);
    idx3 = sub2ind(size(R),fnY+1,fnX);
    idx4 = sub2ind(size(R),fnY+1,fnX+1);
    value1 = (1-(nX-fnX)).*R(idx1) + (nX-fnX).*R(idx2);
    value2 = (1-(nX-fnX)).*R(idx3) + (nX-fnX).*R(idx4);
    value = (1-(nY-fnY)).*value1 + (nY-fnY).*value2;
end
