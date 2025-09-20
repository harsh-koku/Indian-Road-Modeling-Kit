function smoothedPath = smoothTrajectory(waypoints, numPoints)
%smoothTrajectory Generate smooth trajectory between waypoints
%   This function creates a smooth trajectory between given waypoints
%   using spline interpolation, suitable for normal vehicles
%
%   Inputs:
%       waypoints - [N x 3] matrix of waypoints [x, y, z]
%       numPoints - number of points in output trajectory
%
%   Outputs:
%       smoothedPath - [numPoints x 3] matrix of smooth path points

    if nargin < 2
        % Default number of points based on path length
        pathLength = 0;
        for i = 1:size(waypoints, 1)-1
            pathLength = pathLength + norm(waypoints(i+1, :) - waypoints(i, :));
        end
        numPoints = max(20, round(pathLength * 1.5)); % 1.5 points per meter
    end
    
    if size(waypoints, 1) < 2
        error('At least 2 waypoints are required');
    end
    
    % Calculate cumulative distances along the waypoint path
    distances = zeros(size(waypoints, 1), 1);
    for i = 2:size(waypoints, 1)
        distances(i) = distances(i-1) + norm(waypoints(i, :) - waypoints(i-1, :));
    end
    
    % Normalize distances to [0, 1]
    totalDistance = distances(end);
    if totalDistance == 0
        % All waypoints are the same
        smoothedPath = repmat(waypoints(1, :), numPoints, 1);
        return;
    end
    
    normalizedDistances = distances / totalDistance;
    
    % Create interpolation points
    t = linspace(0, 1, numPoints);
    
    % Initialize output
    smoothedPath = zeros(numPoints, 3);
    
    % Interpolate each dimension separately
    for dim = 1:3
        if size(waypoints, 1) == 2
            % Linear interpolation for 2 points
            smoothedPath(:, dim) = interp1(normalizedDistances, waypoints(:, dim), t, 'linear');
        elseif size(waypoints, 1) == 3
            % Quadratic interpolation for 3 points
            smoothedPath(:, dim) = interp1(normalizedDistances, waypoints(:, dim), t, 'pchip');
        else
            % Spline interpolation for 4+ points
            smoothedPath(:, dim) = interp1(normalizedDistances, waypoints(:, dim), t, 'spline');
        end
    end
    
    % Add slight smoothing to avoid sharp corners
    if numPoints > 10
        smoothingWindow = max(3, round(numPoints * 0.02)); % 2% of path length
        smoothedPathCopy = smoothedPath;
        
        for i = smoothingWindow+1:numPoints-smoothingWindow
            window = smoothedPathCopy(i-smoothingWindow:i+smoothingWindow, :);
            smoothedPath(i, :) = mean(window, 1) * 0.2 + smoothedPathCopy(i, :) * 0.8;
        end
    end
    
    fprintf('Generated smooth trajectory with %d points\n', numPoints);
end