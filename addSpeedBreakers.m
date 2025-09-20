function speedBreakerData = addSpeedBreakers(scenario, numSpeedBreakers)
%addSpeedBreakers Add speed breakers to driving scenario
%   This function adds speed breakers at random locations to simulate
%   typical Indian road conditions where speed breakers are very common
%
%   Inputs:
%       scenario - drivingScenario object
%       numSpeedBreakers - number of speed breakers to add
%
%   Outputs:
%       speedBreakerData - struct array containing speed breaker information

    % Initialize output
    speedBreakerData = struct('Location', {}, 'Width', {}, 'Height', {}, 'Type', {});
    
    % Get road information from scenario
    roads = scenario.Roads;
    if isempty(roads)
        warning('No roads found in scenario. Cannot add speed breakers.');
        return;
    end
    
    % Speed breaker characteristics (typical for Indian roads)
    speedBreakerTypes = {'Standard', 'Rumble_Strip', 'High_Hump', 'Road_Hump'};
    widths = [3.0, 1.5, 4.0, 3.5];      % meters (across road width)
    heights = [0.10, 0.05, 0.15, 0.12]; % meters (elevation)
    
    for i = 1:numSpeedBreakers
        % Select random road
        roadIdx = randi(length(roads));
        selectedRoad = roads(roadIdx);
        
        % Get road center points
        roadCenters = selectedRoad.Centers;
        
        % Select position - speed breakers are often placed at strategic locations
        % Like near schools, hospitals, residential areas, etc.
        segmentIdx = randi(size(roadCenters, 1) - 1);
        t = 0.2 + rand() * 0.6; % Avoid placing too close to road ends
        
        % Interpolate position
        pos = roadCenters(segmentIdx, :) * (1 - t) + roadCenters(segmentIdx + 1, :) * t;
        
        % Calculate road direction
        if segmentIdx < size(roadCenters, 1) - 1
            direction = roadCenters(segmentIdx + 1, :) - roadCenters(segmentIdx, :);
        else
            direction = roadCenters(segmentIdx, :) - roadCenters(segmentIdx - 1, :);
        end
        direction = direction / norm(direction);
        perpendicular = [-direction(2), direction(1), 0];
        
        % Select speed breaker characteristics
        typeIdx = randi(length(speedBreakerTypes));
        sbWidth = widths(typeIdx);
        sbHeight = heights(typeIdx);
        
        % Get road width to span the entire road
        roadWidth = selectedRoad.Lanes.Width(1) * selectedRoad.Lanes.NumLanes;
        
        % Store speed breaker data
        speedBreakerData(i).Location = pos;
        speedBreakerData(i).Width = sbWidth;
        speedBreakerData(i).Height = sbHeight;
        speedBreakerData(i).Type = speedBreakerTypes{typeIdx};
        
        % Add visual representation - create objects across the road width
        numObjects = ceil(roadWidth / 1.0); % One object per meter of road width
        
        for j = 1:numObjects
            % Calculate position across the road
            lateralOffset = (j - numObjects/2 - 0.5) * 1.0;
            objectPos = pos + lateralOffset * perpendicular;
            
            try
                % Create speed breaker segment
                actor = scenario.actor('ClassID', 13, ...
                    'Position', objectPos, ...
                    'Dimensions', [sbWidth, 1.0, sbHeight], ...
                    'Name', sprintf('SpeedBreaker_%d_%d', i, j));
            catch
                % If actor creation fails, just continue
                fprintf('Note: Visual representation for speed breaker %d segment %d not created\n', i, j);
            end
        end
        
        % Add warning signs (common in India)
        if rand() > 0.5  % 50% chance of warning sign
            signPos = pos - 10 * direction + 2 * perpendicular; % 10m before, to the side
            try
                sign = scenario.actor('ClassID', 14, ...
                    'Position', signPos, ...
                    'Dimensions', [0.8, 0.1, 2.0], ...
                    'Name', sprintf('SpeedBreakerSign_%d', i));
            catch
                fprintf('Note: Speed breaker warning sign %d not created\n', i);
            end
        end
        
        % Add reflectors (yellow/white markings)
        numReflectors = 3;
        for k = 1:numReflectors
            reflectorOffset = (k - 2) * roadWidth / 4; % Spread across road
            reflectorPos = pos + reflectorOffset * perpendicular;
            reflectorPos(3) = reflectorPos(3) + sbHeight + 0.01; % Slightly above speed breaker
            
            try
                reflector = scenario.actor('ClassID', 15, ...
                    'Position', reflectorPos, ...
                    'Dimensions', [0.2, 0.2, 0.05], ...
                    'Name', sprintf('Reflector_%d_%d', i, k));
            catch
                % Silent failure for reflectors
            end
        end
    end
    
    fprintf('Added %d speed breakers to the scenario\n', numSpeedBreakers);
end