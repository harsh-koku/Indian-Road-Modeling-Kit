function erraticPath = generateErraticPath(waypoints, vehicleType)
%generateErraticPath Generate erratic driving path for Indian vehicles
%   This function creates realistic erratic driving patterns typical
%   of Indian traffic, especially for auto-rickshaws and motorcycles
%
%   Inputs:
%       waypoints - [N x 3] matrix of waypoints [x, y, z]
%       vehicleType - string indicating vehicle type ('rickshaw', 'bike', etc.)
%
%   Outputs:
%       erraticPath - [M x 3] matrix of path points with erratic behavior

    % Set default vehicle type
    if nargin < 2
        vehicleType = 'rickshaw';
    end
    
    % Parameters based on vehicle type
    switch lower(vehicleType)
        case 'rickshaw'
            % Auto-rickshaws: sudden lane changes, weaving, unpredictable turns
            maxLateralDeviation = 1.5;  % meters
            suddenChangeProb = 0.3;     % probability of sudden movement
            weavingFrequency = 0.8;     % how often they weave
            smoothness = 0.7;           % lower = more jerky movement
            
        case 'bike'
            % Motorcycles: high weaving, quick lane changes, gap exploitation
            maxLateralDeviation = 2.0;
            suddenChangeProb = 0.4;
            weavingFrequency = 1.2;
            smoothness = 0.5;
            
        case 'taxi'
            % Taxis: moderate erratic behavior, sudden stops for passengers
            maxLateralDeviation = 1.2;
            suddenChangeProb = 0.25;
            weavingFrequency = 0.5;
            smoothness = 0.8;
            
        otherwise
            % Default moderate erratic behavior
            maxLateralDeviation = 1.0;
            suddenChangeProb = 0.2;
            weavingFrequency = 0.6;
            smoothness = 0.75;
    end
    
    % Calculate path direction
    startPoint = waypoints(1, :);
    endPoint = waypoints(end, :);
    pathLength = norm(endPoint - startPoint);
    direction = (endPoint - startPoint) / pathLength;
    perpendicular = [-direction(2), direction(1), 0];
    
    % Generate base path with more points for smooth trajectory
    numPoints = max(50, round(pathLength * 2)); % At least 50 points, or 2 per meter
    t = linspace(0, 1, numPoints);
    
    % Interpolate between waypoints
    basePath = zeros(numPoints, 3);
    for i = 1:numPoints
        if size(waypoints, 1) == 2
            % Simple linear interpolation for 2 waypoints
            basePath(i, :) = startPoint * (1 - t(i)) + endPoint * t(i);
        else
            % Spline interpolation for multiple waypoints
            basePath(i, :) = interp1(1:size(waypoints, 1), waypoints, ...
                1 + t(i) * (size(waypoints, 1) - 1), 'spline');
        end
    end
    
    % Add erratic behavior
    erraticPath = basePath;
    
    % Add weaving pattern
    weavingAmplitude = maxLateralDeviation * 0.6;
    for i = 1:numPoints
        % Sinusoidal weaving with random phase shifts
        weavingOffset = weavingAmplitude * sin(2 * pi * weavingFrequency * t(i) + ...
            randn() * 0.5) * (0.5 + 0.5 * rand()); % Random amplitude scaling
        
        erraticPath(i, :) = erraticPath(i, :) + weavingOffset * perpendicular;
    end
    
    % Add sudden lane changes
    for i = 1:numPoints
        if rand() < suddenChangeProb / numPoints % Scaled by number of points
            % Sudden lateral movement
            suddenOffset = (rand() - 0.5) * maxLateralDeviation * 2;
            
            % Apply sudden change over a few points for realism
            changeRange = max(1, round(numPoints * 0.05)); % 5% of path length
            startIdx = max(1, i);
            endIdx = min(numPoints, i + changeRange);
            
            % Smooth transition for the sudden change
            for j = startIdx:endIdx
                weight = exp(-(j - i)^2 / (changeRange^2 / 4)); % Gaussian weighting
                erraticPath(j, :) = erraticPath(j, :) + ...
                    suddenOffset * weight * perpendicular;
            end
        end
    end
    
    % Add random noise based on smoothness parameter
    noiseLevel = (1 - smoothness) * 0.3; % Maximum 0.3m noise
    for i = 2:numPoints-1 % Don't modify start and end points
        noise = randn(1, 3) * noiseLevel;
        noise(3) = 0; % Keep same height
        erraticPath(i, :) = erraticPath(i, :) + noise;
    end
    
    % Add specific vehicle type behaviors
    switch lower(vehicleType)
        case 'rickshaw'
            % Rickshaws often make U-turns or sharp turns
            if rand() < 0.2 && numPoints > 20 % 20% chance of sharp turn
                turnPoint = round(numPoints * (0.3 + 0.4 * rand())); % Turn between 30-70% of path
                turnRadius = 3 + rand() * 5; % 3-8 meter turn radius
                
                % Create sharp turn
                for i = turnPoint:min(numPoints, turnPoint + 10)
                    angle = (i - turnPoint) * pi / 20; % 90 degree turn over 10 points
                    turnOffset = turnRadius * [cos(angle) - 1, sin(angle), 0];
                    
                    % Rotate turn offset to match road orientation
                    rotatedOffset = turnOffset(1) * direction + turnOffset(2) * perpendicular;
                    erraticPath(i, :) = erraticPath(i, :) + rotatedOffset;
                end
            end
            
        case 'bike'
            % Motorcycles exploit gaps and make quick overtaking maneuvers
            if rand() < 0.3 && numPoints > 15 % 30% chance of overtaking maneuver
                overtakeStart = round(numPoints * 0.2);
                overtakeEnd = round(numPoints * 0.8);
                overtakeAmplitude = maxLateralDeviation * 1.5;
                
                for i = overtakeStart:overtakeEnd
                    t_overtake = (i - overtakeStart) / (overtakeEnd - overtakeStart);
                    % Bell curve for overtaking maneuver
                    overtakeOffset = overtakeAmplitude * exp(-((t_overtake - 0.5) / 0.2)^2);
                    erraticPath(i, :) = erraticPath(i, :) + overtakeOffset * perpendicular;
                end
            end
    end
    
    % Smooth the path slightly to avoid unrealistic sharp angles
    % but maintain the erratic character
    smoothingWindow = max(3, round(numPoints * 0.05));
    smoothedPath = erraticPath;
    
    for i = smoothingWindow+1:numPoints-smoothingWindow
        window = erraticPath(i-smoothingWindow:i+smoothingWindow, :);
        smoothedPath(i, :) = mean(window, 1) * (1 - smoothness) + ...
            erraticPath(i, :) * smoothness;
    end
    
    erraticPath = smoothedPath;
    
    % Ensure path starts and ends at specified waypoints
    erraticPath(1, :) = waypoints(1, :);
    erraticPath(end, :) = waypoints(end, :);
    
    fprintf('Generated erratic path for %s with %d points\n', vehicleType, numPoints);
end