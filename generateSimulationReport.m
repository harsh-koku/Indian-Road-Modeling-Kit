function generateSimulationReport(scenario, potholeData, barrierData, speedBreakerData, vendorData)
%generateSimulationReport Generate comprehensive simulation report
%   This function creates a detailed report of the Indian traffic simulation
%   including statistics about road conditions, vehicles, and scenario features
%
%   Inputs:
%       scenario - drivingScenario object
%       potholeData - struct array with pothole information
%       barrierData - struct array with barrier information
%       speedBreakerData - struct array with speed breaker information
%       vendorData - struct array with vendor information

    fprintf('\n');
    fprintf('=====================================\n');
    fprintf('INDIAN TRAFFIC SIMULATION REPORT\n');
    fprintf('=====================================\n');
    
    % Basic scenario information
    fprintf('\n--- SCENARIO OVERVIEW ---\n');
    fprintf('Simulation Duration: %.2f seconds\n', scenario.SimulationTime);
    fprintf('Sample Rate: %.1f Hz\n', 1/scenario.SampleTime);
    fprintf('Total Roads: %d\n', length(scenario.Roads));
    fprintf('Total Vehicles: %d\n', length(scenario.Actors));
    
    % Road network analysis
    fprintf('\n--- ROAD NETWORK ANALYSIS ---\n');
    totalRoadLength = 0;
    totalLanes = 0;
    
    for i = 1:length(scenario.Roads)
        road = scenario.Roads(i);
        roadLength = calculateRoadLength(road);
        totalRoadLength = totalRoadLength + roadLength;
        totalLanes = totalLanes + road.Lanes.NumLanes;
        
        fprintf('Road %d: %.1f meters, %d lanes\n', i, roadLength, road.Lanes.NumLanes);
    end
    
    fprintf('Total Road Length: %.1f meters\n', totalRoadLength);
    fprintf('Average Lanes per Road: %.1f\n', totalLanes / length(scenario.Roads));
    
    % Indian road features analysis
    fprintf('\n--- INDIAN ROAD FEATURES ---\n');
    
    % Potholes
    if ~isempty(potholeData)
        fprintf('\nPotholes (%d total):\n', length(potholeData));
        potholeTypes = {potholeData.Type};
        typeNames = unique(potholeTypes);
        
        for i = 1:length(typeNames)
            count = sum(strcmp(potholeTypes, typeNames{i}));
            fprintf('  %s: %d (%.1f%%)\n', typeNames{i}, count, count/length(potholeData)*100);
        end
        
        avgSize = mean([potholeData.Size]);
        avgDepth = mean([potholeData.Depth]);
        fprintf('  Average Size: %.2f meters\n', avgSize);
        fprintf('  Average Depth: %.2f meters\n', avgDepth);
        fprintf('  Density: %.2f potholes per 100m\n', length(potholeData)/totalRoadLength*100);
    else
        fprintf('Potholes: None\n');
    end
    
    % Construction barriers
    if ~isempty(barrierData)
        fprintf('\nConstruction Barriers (%d zones):\n', length(barrierData));
        barrierTypes = {barrierData.Type};
        typeNames = unique(barrierTypes);
        
        for i = 1:length(typeNames)
            count = sum(strcmp(barrierTypes, typeNames{i}));
            fprintf('  %s: %d zones\n', typeNames{i}, count);
        end
        
        avgLength = mean([barrierData.Length]);
        rightLaneBlocked = sum([barrierData.LaneBlocked]);
        fprintf('  Average Barrier Length: %.1f meters\n', avgLength);
        fprintf('  Right Lane Blocked: %d/%d zones\n', rightLaneBlocked, length(barrierData));
    else
        fprintf('Construction Barriers: None\n');
    end
    
    % Speed breakers
    if ~isempty(speedBreakerData)
        fprintf('\nSpeed Breakers (%d total):\n', length(speedBreakerData));
        speedBreakerTypes = {speedBreakerData.Type};
        typeNames = unique(speedBreakerTypes);
        
        for i = 1:length(typeNames)
            count = sum(strcmp(speedBreakerTypes, typeNames{i}));
            fprintf('  %s: %d\n', typeNames{i}, count);
        end
        
        avgHeight = mean([speedBreakerData.Height]);
        avgWidth = mean([speedBreakerData.Width]);
        fprintf('  Average Height: %.2f meters\n', avgHeight);
        fprintf('  Average Width: %.2f meters\n', avgWidth);
        fprintf('  Density: %.2f per 100m\n', length(speedBreakerData)/totalRoadLength*100);
    else
        fprintf('Speed Breakers: None\n');
    end
    
    % Street vendors
    if ~isempty(vendorData)
        fprintf('\nStreet Vendors (%d total):\n', length(vendorData));
        vendorTypes = {vendorData.Type};
        typeNames = unique(vendorTypes);
        
        for i = 1:length(typeNames)
            count = sum(strcmp(vendorTypes, typeNames{i}));
            fprintf('  %s: %d\n', typeNames{i}, count);
        end
        
        totalCustomers = sum([vendorData.Customers]);
        fprintf('  Total Customers: %d\n', totalCustomers);
        fprintf('  Average Customers per Vendor: %.1f\n', totalCustomers/length(vendorData));
    else
        fprintf('Street Vendors: None\n');
    end
    
    % Vehicle analysis
    fprintf('\n--- VEHICLE ANALYSIS ---\n');
    
    vehicleTypes = {};
    vehicleCounts = [];
    
    for i = 1:length(scenario.Actors)
        actor = scenario.Actors(i);
        
        % Classify vehicles by dimensions and ClassID
        if actor.ClassID == 1 % Car
            vehicleType = 'Car';
        elseif actor.ClassID == 2 % Rickshaw
            vehicleType = 'Auto-Rickshaw';
        elseif actor.ClassID == 3 % Bus
            vehicleType = 'Bus';
        elseif actor.ClassID == 4 % Bike
            vehicleType = 'Motorcycle';
        elseif actor.ClassID == 5 % Truck
            vehicleType = 'Truck';
        else
            vehicleType = 'Other';
        end
        
        % Count vehicle types
        typeIndex = find(strcmp(vehicleTypes, vehicleType));
        if isempty(typeIndex)
            vehicleTypes{end+1} = vehicleType;
            vehicleCounts(end+1) = 1;
        else
            vehicleCounts(typeIndex) = vehicleCounts(typeIndex) + 1;
        end
    end
    
    for i = 1:length(vehicleTypes)
        percentage = vehicleCounts(i) / length(scenario.Actors) * 100;
        fprintf('%s: %d (%.1f%%)\n', vehicleTypes{i}, vehicleCounts(i), percentage);
    end
    
    % Traffic density analysis
    fprintf('\n--- TRAFFIC CHARACTERISTICS ---\n');
    totalVehicles = length(scenario.Actors);
    trafficDensity = totalVehicles / totalRoadLength * 1000; % vehicles per km
    fprintf('Traffic Density: %.1f vehicles/km\n', trafficDensity);
    
    % Calculate road capacity utilization
    % Typical lane capacity in India: ~1800 vehicles/hour/lane
    theoreticalCapacity = totalLanes * 1800; % vehicles/hour/lane
    
    if scenario.SimulationTime > 0
        vehicleFlow = totalVehicles / (scenario.SimulationTime / 3600); % vehicles/hour
        capacityUtilization = vehicleFlow / theoreticalCapacity * 100;
        fprintf('Theoretical Capacity: %.0f vehicles/hour\n', theoreticalCapacity);
        fprintf('Simulated Flow: %.1f vehicles/hour\n', vehicleFlow);
        fprintf('Capacity Utilization: %.1f%%\n', capacityUtilization);
    end
    
    % Indian traffic realism score
    fprintf('\n--- REALISM ASSESSMENT ---\n');
    realismScore = calculateRealismScore(potholeData, barrierData, speedBreakerData, ...
        vendorData, vehicleTypes, vehicleCounts);
    
    fprintf('Indian Traffic Realism Score: %.1f/10\n', realismScore);
    
    if realismScore >= 8
        fprintf('Assessment: Highly realistic Indian traffic conditions\n');
    elseif realismScore >= 6
        fprintf('Assessment: Good representation of Indian traffic\n');
    elseif realismScore >= 4
        fprintf('Assessment: Moderate Indian traffic representation\n');
    else
        fprintf('Assessment: Basic traffic simulation\n');
    end
    
    % Recommendations
    fprintf('\n--- RECOMMENDATIONS ---\n');
    generateRecommendations(realismScore, potholeData, barrierData, speedBreakerData, ...
        vendorData, vehicleTypes, vehicleCounts);
    
    fprintf('\n--- TECHNICAL DETAILS ---\n');
    fprintf('Simulation Method: MATLAB Driving Scenario Designer\n');
    fprintf('Path Generation: Custom Indian traffic algorithms\n');
    fprintf('Asset Library: Indian road conditions and vehicles\n');
    fprintf('Behavior Models: Vehicle-specific Indian driving patterns\n');
    
    fprintf('\n=====================================\n');
    fprintf('END OF SIMULATION REPORT\n');
    fprintf('Generated on: %s\n', datestr(now));
    fprintf('=====================================\n\n');
end

function roadLength = calculateRoadLength(road)
%calculateRoadLength Calculate total length of a road
    roadLength = 0;
    centers = road.Centers;
    
    for i = 1:size(centers, 1) - 1
        segmentLength = norm(centers(i+1, :) - centers(i, :));
        roadLength = roadLength + segmentLength;
    end
end

function score = calculateRealismScore(potholeData, barrierData, speedBreakerData, ...
    vendorData, vehicleTypes, vehicleCounts)
%calculateRealismScore Calculate how realistic the Indian traffic simulation is
    
    score = 0;
    maxScore = 10;
    
    % Road conditions (30% of score)
    roadScore = 0;
    if ~isempty(potholeData)
        roadScore = roadScore + 1; % Potholes present
    end
    if ~isempty(speedBreakerData) && length(speedBreakerData) >= 2
        roadScore = roadScore + 1.5; % Multiple speed breakers (very Indian)
    end
    if ~isempty(barrierData)
        roadScore = roadScore + 0.5; % Construction barriers
    end
    
    roadScore = min(roadScore, 3) / 3 * 3; % Max 3 points
    score = score + roadScore;
    
    % Vehicle diversity (25% of score)
    vehicleScore = 0;
    if any(strcmp(vehicleTypes, 'Auto-Rickshaw'))
        vehicleScore = vehicleScore + 1; % Rickshaws very Indian
    end
    if any(strcmp(vehicleTypes, 'Motorcycle'))
        vehicleScore = vehicleScore + 0.8; % Motorcycles common
    end
    if any(strcmp(vehicleTypes, 'Bus'))
        vehicleScore = vehicleScore + 0.5; % Buses present
    end
    if length(vehicleTypes) >= 4
        vehicleScore = vehicleScore + 0.7; % Good diversity
    end
    
    vehicleScore = min(vehicleScore, 2.5) / 2.5 * 2.5; % Max 2.5 points
    score = score + vehicleScore;
    
    % Street elements (25% of score)
    streetScore = 0;
    if ~isempty(vendorData)
        streetScore = streetScore + 1.5; % Street vendors very Indian
    end
    if ~isempty(speedBreakerData)
        streetScore = streetScore + 1; % Speed breakers common
    end
    
    streetScore = min(streetScore, 2.5) / 2.5 * 2.5; % Max 2.5 points
    score = score + streetScore;
    
    % Complexity and chaos (20% of score)
    chaosScore = 0;
    totalElements = length(potholeData) + length(barrierData) + ...
        length(speedBreakerData) + length(vendorData);
    
    if totalElements >= 10
        chaosScore = chaosScore + 1; % Good complexity
    end
    if totalElements >= 15
        chaosScore = chaosScore + 1; % High complexity (realistic)
    end
    
    chaosScore = min(chaosScore, 2) / 2 * 2; % Max 2 points
    score = score + chaosScore;
    
    score = min(score, maxScore);
end

function generateRecommendations(realismScore, potholeData, barrierData, ...
    speedBreakerData, vendorData, vehicleTypes, vehicleCounts)
%generateRecommendations Generate recommendations to improve simulation
    
    recommendations = {};
    
    if realismScore < 7
        if isempty(find(strcmp(vehicleTypes, 'Auto-Rickshaw'), 1))
            recommendations{end+1} = '• Add auto-rickshaws for authentic Indian traffic';
        end
        
        if length(speedBreakerData) < 3
            recommendations{end+1} = '• Increase speed breakers (very common in India)';
        end
        
        if isempty(vendorData)
            recommendations{end+1} = '• Add street vendors for realistic roadside activity';
        end
        
        if length(potholeData) < 5
            recommendations{end+1} = '• Add more potholes to reflect road conditions';
        end
    end
    
    if length(vehicleCounts) < 4
        recommendations{end+1} = '• Increase vehicle type diversity';
    end
    
    % Check for proper proportions
    totalVehicles = sum(vehicleCounts);
    if totalVehicles > 0
        motorcycleIndex = find(strcmp(vehicleTypes, 'Motorcycle'));
        if ~isempty(motorcycleIndex) && vehicleCounts(motorcycleIndex) / totalVehicles < 0.3
            recommendations{end+1} = '• Increase motorcycle proportion (30%+ typical in India)';
        end
    end
    
    if isempty(recommendations)
        recommendations{end+1} = '• Simulation shows good Indian traffic characteristics';
        recommendations{end+1} = '• Consider adding dynamic elements (traffic lights, pedestrians)';
        recommendations{end+1} = '• Implement weather effects for enhanced realism';
    end
    
    for i = 1:length(recommendations)
        fprintf('%s\n', recommendations{i});
    end
end