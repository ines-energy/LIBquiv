% The script is used to simulated dynamics stress test (DST) as a driving cycle type used to age the cell
% Adjust the parameters "noCycles" and "myLIB.aging_accelerationFactor".
% For example, for a relatively quick "knee" simulation, set noCycles = 20 and myLIB.aging_accelerationFactor = 5.
% This corresponds approximately to a total worth of 100 equivalent full aging cycle (EFC).
% For more information see P. O. Mmeka, M. Dubarry, W. G. Bessler, "Physics-Informed Aging-Sensitive Equivalent Circuit Model for Predicting the Knee in Lithium-Ion Batteries", J. Electrochem. Soc. 172 (2025), 080538, https://doi.org/10.1149/1945-7111/adf9cb.  

% clear memory
clear all

% add path to LIBquiv class
addpath("../../../src/matlab/");

% create virtual battery object and cyclic aging duration
myLIB = Panasonic_NCR18650B_3350mAh;
myLIB.aging_accelerationFactor = 5; % All aging rates are multiplied with this factor for accelerated aging simulations; Set to > 1 if you want to save computation time

% initialize with 50 % SOC and fetch initial cell capacity
myLIB.init(0.5);
C_0 = myLIB.C_N;
fprintf('Initial capacity: %.5f Ah\n',C_0/3600);


% Cycle the cell
% -------------------------------------------------------------------------

% Define the cell operation characteristics
% This protocol replicates the experiments by G. Baure, M. Dubarry, 
% "Synthetic vs. Real Driving Cycles: A Comparison of Electric Vehicle Battery Degradation", 
% Batteries 5 (2019), 42, https://doi.org/10.3390/batteries5020042.
noCycles = 10;  % [-] Number of cycles to simulate. Adjust accordingly.
V_max = 4.2; % [V] Charge cut-off voltage
V_min = 2.5; % [V] Discharge cut-off voltage
I_chg = 1.6750; % [A] Current used for charging
I_cutoff = 0.065; % [A] Cutoff current for CV phase
P_max = 19.42; % [W] Power corresponding to 100 % in the DST cycle
SOC_IR = 0.5;  % [-] SOC at which IR is evaluated

% DST driving cycle; taken from USABC electric vehicle Battery Test Procedures Manual. Revision 2, 1996
DST_duration =     [16,28,12,8,16,24,12,8,16,24,12,8,16,36,0.1,7.9,24,8,32,8,44 ]; % [s]
DST_powerPercent = [0,-12.5,-25,12.5,0,-12.5,-25,12.5,0,-12.5,-25,12.5,0,-12.5,-95,-100,-62.5,25,-25,50,0]; % [%] Discharge power

% Prepare results storage
clear C t Q_dis Rsim;
m = 1; % index for storage arrays
t(m) = myLIB.t; % time
C(m) = myLIB.C_N;  % capacity
Q_dis(m) = 0; % total discharged charge
% Internal resistance is calculated from steady-state voltages comparing C/3 and C/5 current rates
R(m) = 1/(3.35/3-3.35/5)*(-myLIB.steadyStateVoltage(298, 3.35/3, SOC_IR)+myLIB.steadyStateVoltage(298, 3.35/5, SOC_IR));

% Loop of the user-given number of cycles
for n = 1:noCycles
    m = m + 1;
    n_save = length(myLIB.all_t); % length of result vectors up to now, needed below to extract charge troughput of this cycle

    % constant-current (CC) charge (I/A, t_max/s, cut-off condition)
    myLIB.CC(-I_chg/50,10,['V > ' num2str(V_max)]); % initial short (10 s) low-current charge for numerical stability
    myLIB.CC(-I_chg,3.35/I_chg*3600*1.5,['V > ' num2str(V_max)]);

    % constant-voltage (CV) charge (V/V, t_max/s, cut-off condition)
    myLIB.CV(V_max,60,['abs(I) < ' num2str(I_cutoff)]); % initial short (60) CV phase for numerical stability
    myLIB.CV(V_max,3600*2,['abs(I) < ' num2str(I_cutoff)]);

    % 2 h rest phase
    myLIB.CC(0,3600*2);

    % now apply consecutive DST protocol until discharge cut-off is reached
    reachedEndOfDischarge = 0;
    while(~reachedEndOfDischarge)
        fprintf('Cycle %d of %d, SOC = %.2f\n',n, noCycles, myLIB.SOC);
        for nDST = 1:length(DST_duration)
            % constant-power (CP) discharge (P/W, t_max/s, cut-off condition)
            myLIB.CP(-DST_powerPercent(nDST)/100*P_max,DST_duration(nDST),['V < ' num2str(V_min)]);
            if myLIB.V < V_min
                reachedEndOfDischarge = 1;
                break;
            end
        end
    end

    % 4 h rest phase
    myLIB.CC(0,3600*4);

    % store simulation results at end of cycle
    t(m) = myLIB.t; % [s] time
    C(m) = myLIB.C_N; % [As] cell capacity
    Q_cycle = cumtrapz(myLIB.all_t(n_save:end),abs(myLIB.all_I(n_save:end))); % [As] charge throughput for the this loop
    Q_dis(m) = Q_dis(m-1) + Q_cycle(end)/2; % [As] cumulative discharge charge throughput. Factor of 2 because Q_cycle includes both charge and discharge.
    R(m) = 1/(3.35/3-3.35/5)*(-myLIB.steadyStateVoltage(298, 3.35/3, SOC_IR)+myLIB.steadyStateVoltage(298, 3.35/5, SOC_IR)); % Internal resistance is calculated from steady-state voltages comparing C/3 and C/5 current rates
    EFC = Q_dis/C_0; % number of equivalent full cycles (EFC)
end

fprintf('Final capacity: %.5f Ah\n',myLIB.C_N/3600);


%% Final plots

figure(1);
yyaxis left
plot((myLIB.all_t(6150:7555)-myLIB.all_t(6150))/3600, myLIB.all_V(6150:7555));
xlabel('Time / h'); 
ylabel('Cell voltage / V');
xlabel('Time / h');
yyaxis right
plot((myLIB.all_t(6150:7555)-myLIB.all_t(6150))/3600, -myLIB.all_I(6150:7555));
xlabel('Time / h'); 
ylabel('Cell current / A');
legend('Voltage','Current','Location','SW','NumColumns',1);
set(gca,'FontSize',20);

figure(2);
yyaxis left
plot(t*myLIB.aging_accelerationFactor/3600,C/3600);
xlabel('Time / h'); 
ylabel('Capacity / Ah')
yyaxis right
plot(t*myLIB.aging_accelerationFactor/3600,R);
xlabel('Time / h'); 
ylabel('Internal resistance / \Omega');
ylim([0.05 0.13])
legend('Capacity','Internal resistance','Location','SW');
set(gca,'FontSize',20);

figure(3);
plot(myLIB.all_t*myLIB.aging_accelerationFactor/3600, (myLIB.all_aging_Q_LLI_NE+myLIB.all_aging_Q_LLI_PE)/3600);
hold on
plot(myLIB.all_t*myLIB.aging_accelerationFactor/3600, (myLIB.all_aging_Q_LAM_NE)/3600);
plot(myLIB.all_t*myLIB.aging_accelerationFactor/3600, (myLIB.all_aging_Q_LAM_PE)/3600);
hold off
xlabel('Time / h'); 
ylabel('Degradation mode / Ah');
legend('Q_{LLI}','Q_{LAM}^{NE}','Q_{LAM}^{PE}','Location','NW','NumColumns',1);
set(gca,'FontSize',20);


