%% Indian Traffic Simulation Prototype
% This script demonstrates a solution for accelerating high-fidelity 
% road network modeling for Indian traffic simulations.
% 
% Features:
% - Asset library for Indian road conditions (potholes, barricades, etc.)
% - Driver behavior models for Indian vehicles
% - Automatic scenario generation
% - Integration with MATLAB Driving Scenario Designer

%% Clear workspace and initialize
clear; clc; close all;

% Check for required toolboxes
if ~license('test', 'Automated_Driving_Toolbox')
    error('Automated Driving Toolbox is required for this simulation.');
end

fprintf('=== Indian Traffic Simulation Prototype ===\n');
fprintf('Initializing simulation environment...\n');

%% Create base driving scenario
scenario = drivingScenario;
scenario.SampleTime = 0.1; % 10 Hz simulation

%% Define road network (example: typical Indian junction)
% Main road - 4 lanes with median
roadCenters = [-100 0 0; -50 0 0; 0 0 0; 50 0 0; 100 0 0];
roadWidth = 8; % 8 meters wide (2 lanes each direction)
road1 = road(scenario, roadCenters, 'Lanes', lanespec(2, 'Width', 2));

% Cross road - 3 lanes (common in India)
roadCenters2 = [0 -80 0; 0 -30 0; 0 0 0; 0 30 0; 0 80 0];
road2 = road(scenario, roadCenters2, 'Lanes', lanespec(2, 'Width', 1.8));

% Add a service road (common in Indian cities)
roadCenters3 = [-90 15 0; -40 15 0; 10 15 0; 60 15 0; 90 15 0];
road3 = road(scenario, roadCenters3, 'Lanes', lanespec(1, 'Width', 1.5));

fprintf('Base road network created.\n');

%% Add Indian Road Assets using our custom library
fprintf('Adding Indian-specific road features...\n');

% Add potholes (common issue in Indian roads)
potholeData = addIndianPotholes(scenario, 5); % Add 5 random potholes

% Add construction barricades
barrierData = addConstructionBarriers(scenario, 3); % Add 3 barriers

% Add speed breakers (very common in India)
speedBreakerData = addSpeedBreakers(scenario, 4); % Add 4 speed breakers

% Add street vendors/obstacles
vendorData = addStreetVendors(scenario, 2); % Add 2 vendor stalls

fprintf('Indian road features added successfully.\n');

%% Add Indian Vehicle Types with Realistic Behaviors
fprintf('Adding Indian vehicles with realistic behaviors...\n');

% Car - Normal driving
car = vehicle(scenario, 'ClassID', 1, 'Position', [-80 -1.8 0], 'Yaw', 0);
carPath = [-80 -1.8 0; -30 -1.8 0; 20 -1.8 0; 70 -1.8 0];
smoothPath = smoothTrajectory(carPath, 20);
carTrajectory(car, smoothPath, 30); % 30 kmph

% Auto-rickshaw - Erratic lane changing
rickshaw = vehicle(scenario, 'ClassID', 2, 'Position', [-70 1.8 0], 'Yaw', 0, ...
    'Width', 1.5, 'Length', 3, 'Height', 2);
rickshawPath = generateErraticPath([-70 1.8 0; 80 1.8 0], 'rickshaw');
rickshawTrajectory(rickshaw, rickshawPath, 25); % 25 kmph with erratic behavior

% Bus - Large, slow, frequent stops
bus = vehicle(scenario, 'ClassID', 3, 'Position', [-60 -1.8 0], 'Yaw', 0, ...
    'Width', 2.5, 'Length', 12, 'Height', 3.5);
busPath = generateBusPath([-60 -1.8 0; 80 -1.8 0]); % Includes bus stops
busTrajectory(bus, busPath, 20); % 20 kmph with stops

% Motorcycle - Weaving through traffic
bike = vehicle(scenario, 'ClassID', 4, 'Position', [-50 0 0], 'Yaw', 0, ...
    'Width', 0.8, 'Length', 2, 'Height', 1.2);
bikePath = generateWeavingPath([-50 0 0; 80 0 0]);
bikeTrajectory(bike, bikePath, 40); % 40 kmph, weaving

% Truck - Wide, slow, lane discipline issues
truck = vehicle(scenario, 'ClassID', 5, 'Position', [60 1.8 0], 'Yaw', 180, ...
    'Width', 2.5, 'Length', 10, 'Height', 3.8);
truckPath = [60 1.8 0; -80 1.8 0]; % Coming from opposite direction
truckTrajectory(truck, smoothTrajectory(truckPath, 15), 35); % 35 kmph

fprintf('Indian vehicles added with realistic behaviors.\n');

%% Configure sensors (for autonomous vehicle testing)
% Add camera sensor to the car
camera = cameraDetector('Name', 'FrontCamera', ...
    'MaxRange', 50, ...
    'DetectionCoordinates', 'Sensor cartesian', ...
    'MountingLocation', [3.4 0 1.2], ...
    'MountingAngles', [0 0 0]);

% Add lidar sensor
lidar = lidarPointCloudGenerator('Name', 'Lidar', ...
    'MaxRange', 60, ...
    'ElevationLimits', [-10 10], ...
    'AzimuthLimits', [-180 180], ...
    'MountingLocation', [0 0 1.8]);

% Attach sensors to the car
attachDetector(car, camera);
% attachDetector(car, lidar); % Uncomment if lidar toolbox is available

fprintf('Sensors configured.\n');

%% Run Simulation
fprintf('Starting simulation...\n');

% Create figure for visualization
figure('Name', 'Indian Traffic Simulation', 'Position', [100 100 1200 800]);

% Plot the scenario
plot(scenario, 'RoadCenters', 'on', 'Centerline', 'on');
title('Indian Traffic Simulation - Real-world Conditions');
xlabel('X Position (m)'); ylabel('Y Position (m)');
legend('Road', 'Centerline', 'Car', 'Rickshaw', 'Bus', 'Bike', 'Truck');

% Animation loop
while advance(scenario)
    % Update plot
    plot(scenario);
    
    % Get sensor data (example with camera)
    if hasData(camera)
        detections = camera();
        % Process detections here
    end
    
    % Pause for real-time visualization
    pause(scenario.SampleTime);
end

fprintf('Simulation completed!\n');

%% Generate Report
generateSimulationReport(scenario, potholeData, barrierData, speedBreakerData, vendorData);

fprintf('=== Simulation Summary ===\n');
fprintf('Total simulation time: %.1f seconds\n', scenario.SimulationTime);
fprintf('Road features added: %d potholes, %d barriers, %d speed breakers, %d vendors\n', ...
    length(potholeData), length(barrierData), length(speedBreakerData), length(vendorData));
fprintf('Vehicles simulated: 5 (Car, Rickshaw, Bus, Bike, Truck)\n');
fprintf('Prototype demonstrates realistic Indian traffic conditions.\n');