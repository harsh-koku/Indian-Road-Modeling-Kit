function barrierData = addConstructionBarriers(scenario, numBarriers)
%addConstructionBarriers Add construction barriers to driving scenario
%   This function adds construction barriers at random locations to
%   simulate typical Indian road construction zones
%
%   Inputs:
%       scenario - drivingScenario object
%       numBarriers - number of barrier zones to add
%
%   Outputs:
%       barrierData - struct array containing barrier information

    % Initialize output
    barrierData = struct('Location', {}, 'Length', {}, 'Type', {}, 'LaneBlocked', {});
    
    % Get road information from scenario
    roads = scenario.Roads;
    if isempty(roads)
        warning('No roads found in scenario. Cannot add barriers.');
        return;
    end
    
    % Barrier characteristics (typical for Indian construction zones)
    barrierTypes = {'Orange_Cones', 'Metal_Barriers', 'Plastic_Barriers', 'Temporary_Wall'};
    minLength = [5, 10, 15, 20];  % meters
    maxLength = [15, 25, 30, 40]; % meters
    
    for i = 1:numBarriers
        % Select random road
        roadIdx = randi(length(roads));
        selectedRoad = roads(roadIdx);
        
        % Get road center points
        roadCenters = selectedRoad.Centers;
        
        % Select random position along the road
        segmentIdx = randi(size(roadCenters, 1) - 1);
        t = rand(); % Random position along segment
        
        % Interpolate position
        pos = roadCenters(segmentIdx, :) * (1 - t) + roadCenters(segmentIdx + 1, :) * t;
        
        % Determine which lane to block (common in Indian construction)
        laneWidth = selectedRoad.Lanes.Width(1);
        numLanes = selectedRoad.Lanes.NumLanes;
        
        % Randomly select lane to block (usually outer lane)
        if rand() > 0.3  % 70% chance to block outer lane
            laneOffset = (numLanes/2 - 0.5) * laneWidth;
        else  % 30% chance to block inner lane
            laneOffset = -(numLanes/2 - 0.5) * laneWidth;
        end
        
        % Calculate road direction for barrier placement
        if segmentIdx < size(roadCenters, 1) - 1
            direction = roadCenters(segmentIdx + 1, :) - roadCenters(segmentIdx, :);
        else
            direction = roadCenters(segmentIdx, :) - roadCenters(segmentIdx - 1, :);
        end
        direction = direction / norm(direction);
        perpendicular = [-direction(2), direction(1), 0];
        
        % Calculate barrier position
        barrierPos = pos + laneOffset * perpendicular;
        
        % Select barrier characteristics
        typeIdx = randi(length(barrierTypes));
        barrierLength = minLength(typeIdx) + rand() * (maxLength(typeIdx) - minLength(typeIdx));
        
        % Store barrier data
        barrierData(i).Location = barrierPos;
        barrierData(i).Length = barrierLength;
        barrierData(i).Type = barrierTypes{typeIdx};
        barrierData(i).LaneBlocked = laneOffset > 0; % true if right lane blocked
        
        % Add multiple barrier objects to represent the construction zone
        numBarrierObjects = ceil(barrierLength / 2); % One object every 2 meters
        
        for j = 1:numBarrierObjects
            % Calculate position along the barrier
            objectPos = barrierPos + (j - 1) * 2 * direction;
            
            try
                % Create barrier object
                actor = scenario.actor('ClassID', 11, ...
                    'Position', objectPos, ...
                    'Dimensions', [0.5, 0.5, 1.0], ...
                    'Name', sprintf('Barrier_%d_%d', i, j));
            catch
                % If actor creation fails, just continue
                fprintf('Note: Visual representation for barrier %d object %d not created\n', i, j);
            end
        end
        
        % Add construction worker (occasionally present)
        if rand() > 0.7  % 30% chance of worker presence
            workerPos = barrierPos + 3 * perpendicular; % Worker standing nearby
            try
                worker = scenario.actor('ClassID', 12, ...
                    'Position', workerPos, ...
                    'Dimensions', [0.6, 0.6, 1.8], ...
                    'Name', sprintf('Worker_%d', i));
            catch
                fprintf('Note: Construction worker %d not created\n', i);
            end
        end
    end
    
    fprintf('Added %d construction barrier zones to the scenario\n', numBarriers);
end