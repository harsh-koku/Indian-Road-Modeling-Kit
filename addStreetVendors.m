function vendorData = addStreetVendors(scenario, numVendors)
%addStreetVendors Add street vendors to driving scenario
%   This function adds street vendors and roadside stalls to simulate
%   typical Indian road conditions where vendors occupy road space
%
%   Inputs:
%       scenario - drivingScenario object
%       numVendors - number of street vendors to add
%
%   Outputs:
%       vendorData - struct array containing vendor information

    % Initialize output
    vendorData = struct('Location', {}, 'Size', {}, 'Type', {}, 'Customers', {});
    
    % Get road information from scenario
    roads = scenario.Roads;
    if isempty(roads)
        warning('No roads found in scenario. Cannot add street vendors.');
        return;
    end
    
    % Street vendor characteristics (typical for Indian roads)
    vendorTypes = {'Fruit_Cart', 'Tea_Stall', 'Flower_Vendor', 'Food_Cart', 'Newspaper_Stand', 'Repair_Shop'};
    vendorSizes = {[2, 1.5, 1.5], [3, 2, 2.5], [1.5, 1, 1.2], [2.5, 1.5, 2], [1, 1, 1.8], [4, 3, 2]};
    
    for i = 1:numVendors
        % Select random road (prefer main roads for vendors)
        roadIdx = randi(length(roads));
        selectedRoad = roads(roadIdx);
        
        % Get road center points
        roadCenters = selectedRoad.Centers;
        
        % Select position along the road - vendors prefer intersections and busy areas
        segmentIdx = randi(size(roadCenters, 1) - 1);
        t = rand(); % Random position along segment
        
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
        
        % Place vendor on roadside (typically encroaching on road space)
        roadWidth = selectedRoad.Lanes.Width(1) * selectedRoad.Lanes.NumLanes;
        
        % Vendors typically set up on the side but often encroach into the road
        sideOffset = (roadWidth/2 + 1) + rand() * 2; % 1-3 meters from road edge
        if rand() > 0.5
            sideOffset = -sideOffset; % Other side of road
        end
        
        % Some vendors encroach more into the road (common in India)
        if rand() > 0.7  % 30% chance of significant encroachment
            sideOffset = sideOffset * 0.6; % Closer to road center
        end
        
        vendorPos = pos + sideOffset * perpendicular;
        
        % Select vendor characteristics
        typeIdx = randi(length(vendorTypes));
        vendorSize = vendorSizes{typeIdx};
        
        % Store vendor data
        vendorData(i).Location = vendorPos;
        vendorData(i).Size = vendorSize;
        vendorData(i).Type = vendorTypes{typeIdx};
        vendorData(i).Customers = randi([0, 3]); % 0-3 customers
        
        % Add main vendor stall/cart
        try
            vendor = scenario.actor('ClassID', 16, ...
                'Position', vendorPos, ...
                'Dimensions', vendorSize, ...
                'Name', sprintf('Vendor_%s_%d', vendorTypes{typeIdx}, i));
        catch
            fprintf('Note: Visual representation for vendor %d not created\n', i);
        end
        
        % Add customers around the vendor
        for j = 1:vendorData(i).Customers
            % Place customers around the vendor
            angle = rand() * 2 * pi;
            distance = 1 + rand() * 2; % 1-3 meters from vendor
            customerPos = vendorPos + distance * [cos(angle), sin(angle), 0];
            
            try
                customer = scenario.actor('ClassID', 17, ...
                    'Position', customerPos, ...
                    'Dimensions', [0.6, 0.6, 1.7], ...
                    'Name', sprintf('Customer_%d_%d', i, j));
            catch
                % Silent failure for customers
            end
        end
        
        % Add parked vehicles near vendors (very common)
        if rand() > 0.4  % 60% chance of parked vehicle
            % Motorcycles and rickshaws often park near vendors
            vehicleTypes = {'Motorcycle', 'Rickshaw', 'Car'};
            vehicleProbs = [0.5, 0.3, 0.2]; % Probabilities
            vehicleIdx = randsample(1:3, 1, true, vehicleProbs);
            
            vehicleSizes = {[2, 0.8, 1.2], [3, 1.5, 2], [4.5, 1.8, 1.5]};
            
            % Park vehicle slightly offset from vendor
            parkingOffset = 2 + rand() * 3; % 2-5 meters away
            parkingAngle = (rand() - 0.5) * pi; % Random angle
            parkingDir = [cos(parkingAngle), sin(parkingAngle), 0];
            parkingPos = vendorPos + parkingOffset * parkingDir;
            
            % Ensure parking position is reasonable (not too far from road)
            distFromRoad = abs(dot(parkingPos - pos, perpendicular));
            if distFromRoad < roadWidth * 1.5  % Within reasonable distance
                try
                    parkedVehicle = scenario.actor('ClassID', 18, ...
                        'Position', parkingPos, ...
                        'Dimensions', vehicleSizes{vehicleIdx}, ...
                        'Name', sprintf('Parked%s_%d', vehicleTypes{vehicleIdx}, i));
                catch
                    % Silent failure for parked vehicles
                end
            end
        end
        
        % Add vendor accessories (signboards, umbrellas, etc.)
        if rand() > 0.6  % 40% chance of signboard
            signPos = vendorPos + [0, 0, vendorSize(3) + 0.5];
            try
                sign = scenario.actor('ClassID', 19, ...
                    'Position', signPos, ...
                    'Dimensions', [1.0, 0.1, 0.8], ...
                    'Name', sprintf('VendorSign_%d', i));
            catch
                % Silent failure for signs
            end
        end
    end
    
    fprintf('Added %d street vendors to the scenario\n', numVendors);
end