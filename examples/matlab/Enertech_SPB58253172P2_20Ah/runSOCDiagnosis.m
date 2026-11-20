% runSOCDiagnosis.m
% Voltage-controlled LIBquiv simulation using measured data.

% Path to LIBquiv class
addpath("../../../src/matlab/");

% Create LIBquiv battery object 
myLIB = Enertech_SPB58253172P2_20Ah;


% ========================================================================
% Read experimental data 
% ========================================================================
% Experiments from from J. A. Braun, R. Behmann, D. Schmider, and W. G. Bessler, 
% "State of charge and state of health diagnosis of batteries with voltage-controlled models", 
% J. Power Sources 544, 231828 (2022), https://doi.org/10.1016/j.jpowsour.2022.231828. 
% Research data on Zenodo, https://doi.org/10.5281/zenodo.6817725.
data = readmatrix("Experimental_data_fresh_cell.csv");
tExp = data(:,1);
IExp = data(:,2);
VExp = data(:,3);

% Define simulation sections. Because the data set is large (ca. 100 h), we
% simulate only parts of the data (full cycles, half cycles, WLTP cycles)
idxFull = tExp/3600 >= 0    & tExp/3600 <= 5.0;
idxHalf = tExp/3600 >= 28.0 & tExp/3600 <= 33.0;
idxWLTP = tExp/3600 >= 78.5 & tExp/3600 <= 83.5;

% Experimental data: full cycles
tExpFull = tExp(idxFull);
tExpFull = tExpFull - tExpFull(1);
VExpFull = VExp(idxFull);
IExpFull = IExp(idxFull);

% Experimental data: half cycles
tExpHalf = tExp(idxHalf);
tExpHalf = tExpHalf - tExpHalf(1);
VExpHalf = VExp(idxHalf);
IExpHalf = IExp(idxHalf);

% Experimental data: WLTP cycles
tExpWLTP = tExp(idxWLTP);
tExpWLTP = tExpWLTP - tExpWLTP(1);
VExpWLTP = VExp(idxWLTP);
IExpWLTP = IExp(idxWLTP);


% ========================================================================
% Full cycles: Figures 1 to 3
% ========================================================================
fprintf("Simulating full cycles (takes a few seconds)...\n")

myLIB.init(0); % initialze simulation with 0 % SOC
myLIB.CV(VExpFull,tExpFull); % carry out voltage-controlled simulation

ISimFull   = myLIB.all_I;
SOCSimFull = myLIB.all_SOC;
tSimFull = myLIB.all_t;
tSimFull = tSimFull - tSimFull(1);


% Figure 1: Full cycles - Voltage
figure(1);
plot(tExpFull/3600,VExpFull,'LineWidth',1.0);
set(gca,'FontSize',20);
xlabel('Time / h');
ylabel('Voltage / V');


% Figure 2: Full cycles - Current
figure(2);
plot(tExpFull/3600,IExpFull,'LineWidth',1.0);
hold on;
plot(tSimFull/3600,ISimFull,'LineWidth',1.0);
hold off;
set(gca,'FontSize',20);
xlabel('Time / h');
ylabel('Current / A');
legend(...
    'Experimental current',...
    'Simulated current',...
    'Location','northeast');

% Figure 3: Full cycles - State of charge
figure(3);
plot(tSimFull/3600,SOCSimFull*100,'LineWidth',1.0);
set(gca,'FontSize',20);
xlabel('Time / h');
ylabel('State of charge / %');


%% ========================================================================
% Half cycles: Figures 4 to 6
% ========================================================================
fprintf("Simulating half cycles (takes a few seconds)...\n")

myLIB.init(0.25)
myLIB.CV(VExpHalf,tExpHalf);

tSimHalf   = myLIB.all_t;
ISimHalf   = myLIB.all_I;
SOCSimHalf = myLIB.all_SOC;
tSimHalf   = tSimHalf - tSimHalf(1);

% Figure 4: Partial cycles - Voltage
figure(4);
plot(tExpHalf/3600,VExpHalf,'LineWidth',1.0);
set(gca,'FontSize',20);
xlabel('Time / h');
ylabel('Voltage / V');

% Figure 5: Partial cycles - Current
figure(5);
plot(tExpHalf/3600,IExpHalf,'LineWidth',1.0);
hold on;
plot(tSimHalf/3600,ISimHalf,'LineWidth',1.0);
hold off;
set(gca,'FontSize',20);
xlabel('Time / h');
ylabel('Current / A');
legend(...
    'Experimental current',...
    'Simulated current',...
    'Location','northeast');

% Figure 6: Half cycles - State of charge
figure(6);
plot(tSimHalf/3600,SOCSimHalf*100,'LineWidth',1.0);
set(gca,'FontSize',20);
xlabel('Time / h');
ylabel('State of charge / %');


%% ========================================================================
% WLTP cycles: Figures 7 to 9
% ========================================================================
fprintf("Simulating WLTP cycles (takes a few seconds)...\n")

myLIB.init(1); % initialze simulation with 100 % SOC
myLIB.CV(VExpWLTP,tExpWLTP); % carry out voltage-controlled simulation

tSimWLTP   = myLIB.all_t;
ISimWLTP   = myLIB.all_I;
SOCSimWLTP = myLIB.all_SOC;

% Figure 7: WLTP cycles - Voltage
figure(7);
plot(tExpWLTP/3600,VExpWLTP,'LineWidth',1.0);
set(gca,'FontSize',20);
xlabel('Time / h');
ylabel('Voltage / V');

% Figure 8: WLTP cycles - Current
figure(8);
plot(tExpWLTP/3600,IExpWLTP,'LineWidth',1.0);
hold on;
plot(tSimWLTP/3600,ISimWLTP,'LineWidth',1.0);
hold off;
set(gca,'FontSize',20);
xlabel('Time / h');
ylabel('Current / A');
legend('Exp.', 'Sim.', 'Location','northeast');

% Figure 9: WLTP cycles - State of charge
figure(9);
plot(tSimWLTP/3600,SOCSimWLTP*100,'LineWidth',1.0);
set(gca,'FontSize',20);
xlabel('Time / h');
ylabel('State of charge / %');

fprintf("Simulation done.\n")