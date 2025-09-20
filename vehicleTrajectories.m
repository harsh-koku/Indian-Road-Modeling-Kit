function vehicleTrajectories()
%vehicleTrajectories Define trajectory assignment functions for vehicles
%   This file contains functions to assign trajectories to different
%   types of vehicles in the driving scenario

end

function carTrajectory(vehicle, path, speed)
%carTrajectory Assign smooth trajectory to a car
%   Assigns a smooth, predictable trajectory to a car vehicle
%
%   Inputs:
%       vehicle - vehicle object from drivingScenario
%       path - [N x 3] matrix of waypoints
%       speed - target speed in km/h

    if nargin < 3
        speed = 30; % Default 30 km/h
    end
    
    % Convert speed to m/s
    speedMS = speed / 3.6;
    
    % Calculate time intervals based on path length and speed
    pathLengths = zeros(size(path, 1) - 1, 1);
    for i = 1:size(path, 1) - 1
        pathLengths(i) = norm(path(i+1, :) - path(i, :));
    end
    
    totalDistance = sum(pathLengths);
    totalTime = totalDistance / speedMS;
    
    % Create time vector
    times = zeros(size(path, 1), 1);
    for i = 2:size(path, 1)
        times(i) = times(i-1) + pathLengths(i-1) / speedMS;
    end
    
    % Assign trajectory to vehicle
    trajectory(vehicle, path, speedMS, times);
    
    fprintf('Assigned car trajectory: %.1f km/h over %.1f meters\n', speed, totalDistance);
end

function rickshawTrajectory(vehicle, path, speed)
%rickshawTrajectory Assign erratic trajectory to a rickshaw
%   Assigns an erratic, unpredictable trajectory to a rickshaw
%
%   Inputs:
%       vehicle - vehicle object from drivingScenario
%       path - [N x 3] matrix of waypoints
%       speed - target speed in km/h (with variations)

    if nargin < 3
        speed = 25; % Default 25 km/h
    end
    
    % Convert speed to m/s
    baseSpeedMS = speed / 3.6;
    
    % Calculate variable speeds for erratic behavior
    speeds = zeros(size(path, 1), 1);
    times = zeros(size(path, 1), 1);
    
    for i = 1:size(path, 1)
        % Rickshaws have variable speeds with sudden changes
        speedVariation = 0.7 + 0.6 * rand(); % 70%-130% of base speed
        speeds(i) = baseSpeedMS * speedVariation;
        
        if i > 1
            distance = norm(path(i, :) - path(i-1, :));
            times(i) = times(i-1) + distance / speeds(i);
        end
    end
    
    % Add sudden stops (common for rickshaws)
    if length(times) > 10
        numStops = randi([1, 3]); % 1-3 random stops
        for stopIdx = 1:numStops
            stopPoint = randi([5, length(times) - 5]);
            stopDuration = 0.5 + rand() * 1.5; % 0.5-2 second stops
            
            % Insert stop by adjusting timing
            for j = stopPoint:length(times)
                times(j) = times(j) + stopDuration;
            end
        end
    end
    
    % Assign trajectory to vehicle
    trajectory(vehicle, path, speeds, times);
    
    fprintf('Assigned rickshaw trajectory: %.1f km/h (variable) over %.1f seconds\n', ...
        speed, times(end));
end

function busTrajectory(vehicle, path, speed)
%busTrajectory Assign bus trajectory with stops
%   Assigns a trajectory with bus stops and slow acceleration
%
%   Inputs:
%       vehicle - vehicle object from drivingScenario
%       path - [N x 3] matrix of waypoints
%       speed - target speed in km/h

    if nargin < 3
        speed = 20; % Default 20 km/h for buses
    end
    
    % Convert speed to m/s
    baseSpeedMS = speed / 3.6;
    
    % Calculate variable speeds with stops and slow acceleration
    speeds = zeros(size(path, 1), 1);
    times = zeros(size(path, 1), 1);
    
    % Identify stop locations (assuming they're encoded in the path)
    stopLocations = [];
    for i = 2:size(path, 1) - 1
        % Detect stationary points (bus stops)
        if norm(path(i, :) - path(i-1, :)) < 0.1 && ...
           norm(path(i+1, :) - path(i, :)) < 0.1
            stopLocations = [stopLocations, i];
        end
    end
    
    for i = 1:size(path, 1)
        % Check if we're at a stop
        isAtStop = any(abs(stopLocations - i) < 2);
        
        if isAtStop
            speeds(i) = 0; % Stationary at stops
        else
            % Check if we're accelerating from a stop
            nearStop = false;
            for stopLoc = stopLocations
                if abs(i - stopLoc) <= 10 && i > stopLoc
                    % Accelerating from stop
                    accelFactor = min(1, (i - stopLoc) / 10);
                    speeds(i) = baseSpeedMS * accelFactor;
                    nearStop = true;
                    break;
                elseif abs(i - stopLoc) <= 5 && i < stopLoc
                    % Decelerating to stop
                    decelFactor = (stopLoc - i) / 5;
                    speeds(i) = baseSpeedMS * decelFactor;
                    nearStop = true;
                    break;
                end
            end
            
            if ~nearStop
                speeds(i) = baseSpeedMS;
            end
        end
        
        if i > 1
            distance = norm(path(i, :) - path(i-1, :));
            if speeds(i) > 0
                times(i) = times(i-1) + distance / speeds(i);
            else
                times(i) = times(i-1) + 3; % 3 second stops
            end
        end
    end
    
    % Assign trajectory to vehicle
    trajectory(vehicle, path, speeds, times);
    
    fprintf('Assigned bus trajectory: %.1f km/h with %d stops over %.1f seconds\n', ...
        speed, length(stopLocations), times(end));
end

function bikeTrajectory(vehicle, path, speed)
%bikeTrajectory Assign weaving motorcycle trajectory
%   Assigns a fast, weaving trajectory to a motorcycle
%
%   Inputs:
%       vehicle - vehicle object from drivingScenario
%       path - [N x 3] matrix of waypoints
%       speed - target speed in km/h

    if nargin < 3
        speed = 40; % Default 40 km/h for motorcycles
    end
    
    % Convert speed to m/s
    baseSpeedMS = speed / 3.6;
    
    % Motorcycles have variable speeds with quick acceleration
    speeds = zeros(size(path, 1), 1);
    times = zeros(size(path, 1), 1);
    
    for i = 1:size(path, 1)
        % Variable speed based on maneuvers
        if i < size(path, 1)
            % Check for sharp turns (weaving maneuvers)
            if i > 1
                v1 = path(i, :) - path(i-1, :);
                v2 = path(i+1, :) - path(i, :);
                
                if norm(v1) > 0 && norm(v2) > 0
                    angle = acos(max(-1, min(1, dot(v1/norm(v1), v2/norm(v2)))));
                    
                    if angle > 0.2 % Sharp maneuver
                        speeds(i) = baseSpeedMS * 0.8; % Slight slowdown
                    else
                        speeds(i) = baseSpeedMS * (1.1 + 0.2 * rand()); % Speed up on straight
                    end
                else
                    speeds(i) = baseSpeedMS;
                end
            else
                speeds(i) = baseSpeedMS;
            end
        else
            speeds(i) = baseSpeedMS;
        end
        
        if i > 1
            distance = norm(path(i, :) - path(i-1, :));
            times(i) = times(i-1) + distance / speeds(i);
        end
    end
    
    % Assign trajectory to vehicle
    trajectory(vehicle, path, speeds, times);
    
    fprintf('Assigned motorcycle trajectory: %.1f km/h (variable) over %.1f seconds\n', ...
        speed, times(end));
end

function truckTrajectory(vehicle, path, speed)
%truckTrajectory Assign slow, wide trajectory to a truck
%   Assigns a slow, steady trajectory to a truck with wide turns
%
%   Inputs:
%       vehicle - vehicle object from drivingScenario
%       path - [N x 3] matrix of waypoints
%       speed - target speed in km/h

    if nargin < 3
        speed = 35; % Default 35 km/h for trucks
    end
    
    % Convert speed to m/s
    baseSpeedMS = speed / 3.6;
    
    % Trucks have steady speeds but slow down for turns
    speeds = zeros(size(path, 1), 1);
    times = zeros(size(path, 1), 1);
    
    for i = 1:size(path, 1)
        % Check for turns
        if i > 1 && i < size(path, 1)
            v1 = path(i, :) - path(i-1, :);
            v2 = path(i+1, :) - path(i, :);
            
            if norm(v1) > 0 && norm(v2) > 0
                angle = acos(max(-1, min(1, dot(v1/norm(v1), v2/norm(v2)))));
                
                if angle > 0.1 % Any significant turn
                    speeds(i) = baseSpeedMS * 0.7; % Slow down significantly
                else
                    speeds(i) = baseSpeedMS;
                end
            else
                speeds(i) = baseSpeedMS;
            end
        else
            speeds(i) = baseSpeedMS;
        end
        
        if i > 1
            distance = norm(path(i, :) - path(i-1, :));
            times(i) = times(i-1) + distance / speeds(i);
        end
    end
    
    % Assign trajectory to vehicle
    trajectory(vehicle, path, speeds, times);
    
    fprintf('Assigned truck trajectory: %.1f km/h over %.1f seconds\n', ...
        speed, times(end));
end