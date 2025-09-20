function weavingPath = generateWeavingPath(waypoints)
%generateWeavingPath Generate weaving motorcycle path
%   This function creates a weaving path typical of motorcycles in Indian
%   traffic, exploiting gaps and making quick maneuvers between vehicles
%
%   Inputs:
%       waypoints - [N x 3] matrix of waypoints [x, y, z]
%
%   Outputs:
%       weavingPath - [M x 3] matrix of path points with weaving behavior

    % Motorcycle weaving characteristics
    maxWeavingAmplitude = 2.5;  % Maximum lateral deviation (meters)
    weavingFrequency = 1.5;     % Base weaving frequency
    quicknessFacto = 0.3;       % How quickly changes happen (lower = quicker)
    gapExploitationProb = 0.4;  % Probability of gap exploitation maneuver
    
    % Calculate path parameters
    startPoint = waypoints(1, :);
    endPoint = waypoints(end, :);
    pathLength = norm(endPoint - startPoint);
    direction = (endPoint - startPoint) / pathLength;
    perpendicular = [-direction(2), direction(1), 0];
    
    % Generate base path with high point density for smooth weaving
    numPoints = max(150, round(pathLength * 4)); % High density for motorcycles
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
    
    weavingPath = basePath;
    
    % Add continuous weaving pattern (motorcycles constantly adjust position)
    for i = 1:numPoints
        % Multi-frequency weaving for realistic movement
        primaryWeave = sin(2 * pi * weavingFrequency * t(i));
        secondaryWeave = 0.3 * sin(2 * pi * weavingFrequency * 2.3 * t(i) + pi/4);
        tertiaryWeave = 0.15 * sin(2 * pi * weavingFrequency * 4.1 * t(i) + pi/3);
        
        totalWeave = primaryWeave + secondaryWeave + tertiaryWeave;
        
        % Vary amplitude along the path
        amplitudeVariation = 0.7 + 0.3 * sin(2 * pi * 0.5 * t(i));
        weavingAmplitude = maxWeavingAmplitude * amplitudeVariation;
        
        weavingOffset = weavingAmplitude * totalWeave;
        weavingPath(i, :) = weavingPath(i, :) + weavingOffset * perpendicular;
    end
    
    % Add gap exploitation maneuvers (quick lane changes)
    numGapManeuvers = round(pathLength / 30); % One maneuver every 30 meters on average
    
    for maneuver = 1:numGapManeuvers
        if rand() < gapExploitationProb
            % Random position for gap exploitation
            maneuverStart = round(rand() * (numPoints - 40)) + 20; % Avoid path ends
            maneuverDuration = 15 + randi(10); % 15-25 points duration
            maneuverEnd = min(numPoints - 10, maneuverStart + maneuverDuration);
            
            % Direction of gap exploitation (left or right)
            gapDirection = (rand() > 0.5) * 2 - 1; % +1 or -1
            gapAmplitude = 1.5 + rand() * 1.0; % 1.5-2.5 meters
            
            % Create gap exploitation curve
            for i = maneuverStart:maneuverEnd
                t_gap = (i - maneuverStart) / (maneuverEnd - maneuverStart);
                
                % Use a smooth curve for gap exploitation
                % Accelerate into gap, then smooth out
                if t_gap < 0.4
                    % Quick initial movement into gap
                    gapFactor = sin(t_gap * pi / 0.4) * 0.8;
                elseif t_gap < 0.8
                    % Maintain position in gap
                    gapFactor = 0.8 + 0.2 * sin((t_gap - 0.4) * pi / 0.4);
                else
                    % Smooth exit from gap maneuver
                    gapFactor = cos((t_gap - 0.8) * pi / 0.4);
                end
                
                gapOffset = gapDirection * gapAmplitude * gapFactor;
                weavingPath(i, :) = weavingPath(i, :) + gapOffset * perpendicular;
            end
        end
    end
    
    % Add sudden avoidance maneuvers (react to obstacles)
    numAvoidanceManeuvers = round(pathLength / 50); % Less frequent than gap exploitation
    
    for maneuver = 1:numAvoidanceManeuvers
        if rand() < 0.3 % 30% chance of avoidance maneuver
            avoidanceStart = round(rand() * (numPoints - 20)) + 10;
            avoidanceDuration = 8 + randi(8); % Quick maneuvers: 8-16 points
            avoidanceEnd = min(numPoints - 5, avoidanceStart + avoidanceDuration);
            
            % Quick swerve to avoid obstacle
            swerveDirection = (rand() > 0.5) * 2 - 1;
            swerveAmplitude = 0.8 + rand() * 0.7; % 0.8-1.5 meters (quick, small swerves)
            
            for i = avoidanceStart:avoidanceEnd
                t_avoid = (i - avoidanceStart) / (avoidanceEnd - avoidanceStart);
                
                % Sharp swerve out and back
                if t_avoid < 0.3
                    avoidFactor = sin(t_avoid * pi / 0.3);
                elseif t_avoid < 0.7
                    avoidFactor = 1;
                else
                    avoidFactor = cos((t_avoid - 0.7) * pi / 0.6);
                end
                
                swerveOffset = swerveDirection * swerveAmplitude * avoidFactor;
                weavingPath(i, :) = weavingPath(i, :) + swerveOffset * perpendicular;
            end
        end
    end
    
    % Add speed-dependent path adjustments
    % Motorcycles take tighter lines at higher speeds
    for i = 10:numPoints-10
        % Calculate local curvature
        p1 = weavingPath(i-5, :);
        p2 = weavingPath(i, :);
        p3 = weavingPath(i+5, :);
        
        v1 = p2 - p1;
        v2 = p3 - p2;
        
        if norm(v1) > 0 && norm(v2) > 0
            v1 = v1 / norm(v1);
            v2 = v2 / norm(v2);
            
            % Calculate curvature
            curvature = acos(max(-1, min(1, dot(v1, v2))));
            
            if curvature > 0.05 % If there's significant curvature
                % Motorcycles cut corners and take racing lines
                racingLineOffset = min(0.5, curvature * 2); % Up to 0.5m offset
                
                % Determine inside of turn
                turnDirection = cross([v1, 0], [v2, 0]);
                insideDirection = -sign(turnDirection(3)); % Negative for inside
                
                racingOffset = racingLineOffset * insideDirection * perpendicular;
                weavingPath(i, :) = weavingPath(i, :) + racingOffset;
            end
        end
    end
    
    % Add random micro-adjustments (constant position fine-tuning)
    microAdjustmentAmplitude = 0.1; % Small adjustments
    for i = 2:numPoints-1
        microAdjustment = (rand() - 0.5) * microAdjustmentAmplitude * 2;
        weavingPath(i, :) = weavingPath(i, :) + microAdjustment * perpendicular;
    end
    
    % Apply smoothing to prevent unrealistic sharp movements
    % But preserve the weaving character
    smoothingWindow = max(3, round(numPoints * 0.02)); % Small window
    smoothedPath = weavingPath;
    
    for i = smoothingWindow+1:numPoints-smoothingWindow
        window = weavingPath(i-smoothingWindow:i+smoothingWindow, :);
        smoothedPath(i, :) = mean(window, 1) * 0.15 + weavingPath(i, :) * 0.85;
    end
    
    weavingPath = smoothedPath;
    
    % Ensure path starts and ends at specified waypoints
    weavingPath(1, :) = waypoints(1, :);
    weavingPath(end, :) = waypoints(end, :);
    
    % Smooth connection to endpoints
    connectionRange = min(10, round(numPoints * 0.05));
    for i = 2:connectionRange
        weight = (i - 1) / connectionRange;
        weavingPath(i, :) = waypoints(1, :) * (1 - weight) + weavingPath(i, :) * weight;
    end
    
    for i = numPoints-connectionRange+1:numPoints-1
        weight = (numPoints - i) / connectionRange;
        weavingPath(i, :) = waypoints(end, :) * (1 - weight) + weavingPath(i, :) * weight;
    end
    
    fprintf('Generated motorcycle weaving path with %d points\n', numPoints);
end