% add path to LIBquiv class
addpath("../../../src/matlab/");

% create virtual battery object
myLIB = Eikto_YJT40110413_150Ah;


% Cycle the cell
% -------------------------------------------------------------------------

% initialize with 50 % SOC
myLIB.init(0.5);

% print initial cell voltage
fprintf("Initial voltage: %.3f V\n", myLIB.V);

% CC charge (I/A, t_max/s, cut-off voltage)
myLIB.CC(-75, 10000, "V > 3.6");

% CV charge (V/V, t_max/s, cut-off current)
myLIB.CV(3.6, 10000, "abs(I) < 1.5");

% 1 h rest
myLIB.CC(0, 3600);

% CP discharge (P/W, t_max/s, cut-off voltage)
myLIB.CP(500, 10000, "V < 2.8");

% 30 min rest (I = 0, t_rest/s)
myLIB.CC(0, 1800);

% plot V and I vs. time
figure(1)
myLIB.plot();
set(gca,"FontSize",20)

% plot SOC vs. time
figure(2)
plot(myLIB.all_t/3600, myLIB.all_SOC*100)
xlabel("Time / h"); ylabel("State of charge / %"); set(gca,"FontSize",20)

% plot T vs. time
figure(3)
plot(myLIB.all_t/3600, myLIB.all_T-273.15)
xlabel("Time / h"); ylabel("Temperature / °C"); set(gca,"FontSize",20)


% Electrochemical impedance spectrum (EIS)
% -------------------------------------------------------------------------

% Impedance
Z_freq = 10.^(-3:0.1:6)';
[Z_Re,Z_Im] = myLIB.EIS(Z_freq);

% Nyquist plot
figure(4);
plot(Z_Re,-Z_Im);
xlabel('Re(Z) / \Omega');
ylabel('-Im(Z) / \Omega');
axis equal

% Bode plot
figure(5)
semilogx(Z_freq,Z_Re);
xlabel('Frequency / Hz');
ylabel('Re(Z) / \Omega');

figure(6)
semilogx(Z_freq,-Z_Im);
xlabel('Frequency / Hz');
ylabel('-Im(Z) / \Omega');