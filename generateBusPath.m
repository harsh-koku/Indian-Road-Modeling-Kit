function busPath = generateBusPath(waypoints)
%generateBusPath Generate realistic bus path with stops
%   This function creates a bus path that includes frequent stops,
%   slow acceleration, and wide turning patterns typical of Indian buses
%
%   Inputs:
%       waypoints - [N x 3] matrix of waypoints [x, y, z]
%
%   Outputs:
%       busPath - [M x 3] matrix of path points with bus behavior

    % Bus characteristics
    stopProbability = 0.15;    % 15% chance of stop per 100m
    stopDuration = 3;          % 3 seconds stop duration (in path points)
    maxLateralDrift = 0.8;     % Buses don't weave much but drift slightly
    turningRadius = 8;         % Large turning radius for buses
    
    % Calculate path parameters
    startPoint = waypoints(1, :);
    endPoint = waypoints(end, :);
    pathLength = norm(endPoint - startPoint);
    direction = (endPoint - startPoint) / pathLength;
    perpendicular = [-direction(2), direction(1), 0];
    
    % Generate base path with appropriate density
    numPoints = max(100, round(pathLength * 3)); % More points for smooth bus movement
    t = linspace(0, 1, numPoints);
    
    % Interpolate between waypoints
    basePath = zeros(numPoints, 3);
    for i = 1:numPoints
        if size(waypoints, 1) == 2
            basePath(i, :) = startPoint * (1 - t(i)) + endPoint * t(i);
        else
            basePath(i, :) = interp1(1:size(waypoints, 1), waypoints, ...
                1 + t(i) * (size(waypoints, 1) - 1), 'spline');
        end
    end
    
    busPath = basePath;
    
    % Add bus stops at regular intervals
    stopDistance = 50 + rand() * 30; % Bus stops every 50-80 meters
    numStops = floor(pathLength / stopDistance);
    
    stopLocations = [];
    for stopIdx = 1:numStops
        % Calculate stop position
        stopT = stopIdx * stopDistance / pathLength;
        if stopT < 0.9 % Don't place stops too close to the end
            stopPoint = round(stopT * numPoints);
            stopLocations = [stopLocations, stopPoint];
            
            % Create stop by duplicating points (representing stationary bus)
            stopStart = max(1, stopPoint - round(stopDuration/2));
            stopEnd = min(numPoints, stopPoint + round(stopDuration/2));
            
            % Make bus stationary at stop
            stopPosition = busPath(stopPoint, :);
            for j = stopStart:stopEnd
                busPath(j, :) = stopPosition;
            end
            
            % Add slight lateral movement towards curb during stop
            curbOffset = -0.5 * perpendicular; % Move towards right curb
            for j = stopStart:stopEnd
                busPath(j, :) = busPath(j, :) + curbOffset;
            end
        end
    end
    
    % Add gradual acceleration/deceleration around stops
    for stopPoint = stopLocations
        if stopPoint > 10 && stopPoint < numPoints - 10
            % Deceleration phase (approach to stop)
            for i = max(1, stopPoint - 10):stopPoint
                decelerationFactor = (stopPoint - i) / 10;
                smoothingRadius = 2 + decelerationFactor * 3;
                
                % Smooth the path for deceleration
                if i > smoothingRadius && i < numPoints - smoothingRadius
                    window = busPath(i-smoothingRadius:i+smoothingRadius, :);
                    busPath(i, :) = mean(window, 1);
                end
            end
            
            % Acceleration phase (departure from stop)
            for i = stopPoint:min(numPoints, stopPoint + 15)
                accelerationFactor = (i - stopPoint) / 15;
                if accelerationFactor < 1
                    % Gradual path smoothing during acceleration
                    smoothingRadius = round(3 * (1 - accelerationFactor));
                    if i > smoothingRadius && i < numPoints - smoothingRadius
                        window = basePath(i-smoothingRadius:i+smoothingRadius, :);
                        busPath(i, :) = busPath(i, :) * 0.7 + mean(window, 1) * 0.3;
                    end
                end
            end
        end
    end
    
    % Add slight lateral drift (buses are large and drift slightly)
    driftAmplitude = maxLateralDrift * 0.5;
    driftFrequency = 0.1; % Low frequency drift
    
    for i = 1:numPoints
        % Skip areas near stops to avoid unrealistic movement
        nearStop = false;
        for stopPoint = stopLocations
            if abs(i - stopPoint) < 5
                nearStop = true;
                break;
            end
        end
        
        if ~nearStop
            driftOffset = driftAmplitude * sin(2 * pi * driftFrequency * t(i) + ...
                randn() * 0.2) * (0.8 + 0.2 * rand());
            busPath(i, :) = busPath(i, :) + driftOffset * perpendicular;
        end
    end
    
    % Add wide turning behavior at curves
    % Detect significant direction changes
    for i = 20:numPoints-20
        % Calculate curvature
        p1 = busPath(i-10, :);
        p2 = busPath(i, :);
        p3 = busPath(i+10, :);
        
        v1 = p2 - p1;
        v2 = p3 - p2;
        
        if norm(v1) > 0 && norm(v2) > 0
            v1 = v1 / norm(v1);
            v2 = v2 / norm(v2);
            
            % Calculate angle change
            angle = acos(max(-1, min(1, dot(v1, v2))));
            
            % If significant turn, make it wider
            if angle > 0.1 % More than ~6 degrees
                turnDirection = cross([v1, 0], [v2, 0]);
                turnSign = sign(turnDirection(3));
                
                % Apply wider turning radius
                wideningFactor = min(2, angle * turningRadius);
                lateralOffset = wideningFactor * turnSign * perpendicular;
                
                % Apply widening over a range of points
                wideningRange = 15;
                for j = max(1, i-wideningRange):min(numPoints, i+wideningRange)
                    weight = exp(-((j-i)^2) / (wideningRange^2 / 4));
                    busPath(j, :) = busPath(j, :) + lateralOffset * weight;
                end
            end
        end
    end
    
    % Add random passenger pickup/drop-off events (not at designated stops)
    numRandomStops = round(pathLength / 200); % One random stop per 200m
    for i = 1:numRandomStops
        if rand() < 0.3 % 30% chance of random stop
            randomStopPoint = round(rand() * (numPoints - 20)) + 10;
            
            % Brief stop (shorter than bus stops)
            briefStopDuration = 1;
            stopStart = max(1, randomStopPoint - round(briefStopDuration/2));
            stopEnd = min(numPoints, randomStopPoint + round(briefStopDuration/2));
            
            stopPosition = busPath(randomStopPoint, :);
            for j = stopStart:stopEnd
                busPath(j, :) = stopPosition;
            end
        end
    end
    
    % Smooth the overall path while preserving stops
    smoothedPath = busPath;
    smoothingWindow = 3;
    
    for i = smoothingWindow+1:numPoints-smoothingWindow
        % Check if we're near a stop
        nearStop = false;
        for stopPoint = stopLocations
            if abs(i - stopPoint) < stopDuration
                nearStop = true;
                break;
            end
        end
        
        % Only smooth areas away from stops
        if ~nearStop
            window = busPath(i-smoothingWindow:i+smoothingWindow, :);
            smoothedPath(i, :) = mean(window, 1) * 0.3 + busPath(i, :) * 0.7;
        end
    end
    
    busPath = smoothedPath;
    
    % Ensure path starts and ends at specified waypoints
    busPath(1, :) = waypoints(1, :);
    busPath(end, :) = waypoints(end, :);
    
    fprintf('Generated bus path with %d stops and %d points\n', length(stopLocations), numPoints);
end