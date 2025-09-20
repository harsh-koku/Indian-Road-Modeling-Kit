function potholeData = addIndianPotholes(scenario, numPotholes)
%addIndianPotholes Add realistic potholes to driving scenario
%   This function adds potholes at random locations along the roads
%   to simulate typical Indian road conditions
%
%   Inputs:
%       scenario - drivingScenario object
%       numPotholes - number of potholes to add
%
%   Outputs:
%       potholeData - struct array containing pothole information

    % Initialize output
    potholeData = struct('Location', {}, 'Size', {}, 'Depth', {}, 'Type', {});
    
    % Get road information from scenario
    roads = scenario.Roads;
    if isempty(roads)
        warning('No roads found in scenario. Cannot add potholes.');
        return;
    end
    
    % Pothole characteristics (typical for Indian roads)
    potholeTypes = {'Small', 'Medium', 'Large', 'Cluster'};
    minSize = [0.5, 1.0, 1.5, 2.0];  % meters
    maxSize = [1.0, 2.0, 3.0, 4.0];  % meters
    minDepth = [0.05, 0.10, 0.15, 0.20];  % meters
    maxDepth = [0.10, 0.20, 0.30, 0.40];  % meters
    
    for i = 1:numPotholes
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
        
        % Add random lateral offset (potholes can be off-center)
        laneWidth = selectedRoad.Lanes.Width(1);
        lateralOffset = (rand() - 0.5) * laneWidth * 0.8;
        
        % Calculate perpendicular direction for lateral offset
        if segmentIdx < size(roadCenters, 1) - 1
            direction = roadCenters(segmentIdx + 1, :) - roadCenters(segmentIdx, :);
        else
            direction = roadCenters(segmentIdx, :) - roadCenters(segmentIdx - 1, :);
        end
        direction = direction / norm(direction);
        perpendicular = [-direction(2), direction(1), 0];
        
        finalPos = pos + lateralOffset * perpendicular;
        
        % Select pothole characteristics
        typeIdx = randi(length(potholeTypes));
        potholeSize = minSize(typeIdx) + rand() * (maxSize(typeIdx) - minSize(typeIdx));
        potholeDepth = minDepth(typeIdx) + rand() * (maxDepth(typeIdx) - minDepth(typeIdx));
        
        % Store pothole data
        potholeData(i).Location = finalPos;
        potholeData(i).Size = potholeSize;
        potholeData(i).Depth = potholeDepth;
        potholeData(i).Type = potholeTypes{typeIdx};
        
        % Add visual representation (using scenario objects if available)
        try
            % Create a small barrier or obstacle to represent pothole
            % This is a simplified representation
            actor = scenario.actor('ClassID', 10, ...
                'Position', finalPos, ...
                'Dimensions', [potholeSize, potholeSize, 0.1], ...
                'Name', sprintf('Pothole_%d', i));
        catch
            % If actor creation fails, just store the data
            fprintf('Note: Visual representation for pothole %d not created\n', i);
        end
    end
    
    fprintf('Added %d potholes to the scenario\n', numPotholes);
end