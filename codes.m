% Put this to the TEST CODE SECTION

while true
    vals = nb.reflectanceRead();
    raw = [vals.one, vals.two, vals.three, vals.four, vals.five, vals.six];
    calibrated = zeros(1, 6);

    % Normalize reflectance values
    for i = 1:6
        calibrated(i) = (raw(i) - minVals(i)) / (maxVals(i) - minVals(i));
        calibrated(i) = max(0, min(1, calibrated(i)));  % Clamp between 0 and 1
    end

    % Compute weighted error: use your lab formula
    error = calibrated(1)*(-3) + calibrated(2)*(-2) + calibrated(3)*(-1) + calibrated(4)*(1)+calibrated(5)*(2)+calibrated(6)*(3);

fprintf(['Current reflectance read values are\n' ...
        'one: %.2f, two: %.2f, three: %.2f, four: %.2f\n, five: %.2f\n, six: %.2f\n' ...
        '*********************************************\n' ...
        'Current error value is: %.2f\n'], ...
        vals.one, vals.two, vals.three, vals.four, vals.five, vals.six, error);

end








% lineFollowing Code
function lineFollowing(nb, minVals, maxVals)
    disp("Starting LINE FOLLOWING...");

    threshold = 300;            % Reflectance 'dark' threshold (optional)
    
    while true
        vals = nb.reflectanceRead();
        raw = [vals.one, vals.two, vals.three, vals.four, vals.five, vals.six];
        calibrated = zeros(1, 6);

        % Normalize reflectance values
        for i = 1:6
            calibrated(i) = (raw(i) - minVals(i)) / (maxVals(i) - minVals(i));
            calibrated(i) = max(0, min(1, calibrated(i)));  % Clamp between 0 and 1
        end
    
        % Compute weighted error: use your lab formula
        error = calibrated(1)*(-3) + calibrated(2)*(-2) + calibrated(3)*(-1) + calibrated(4)*(1)+calibrated(5)*(2)+calibrated(6)*(3);
    
        fprintf(['Current reflectance read values are\n' ...
        'one: %.2f, two: %.2f, three: %.2f, four: %.2f\n, five: %.2f\n, six: %.2f\n' ...
        '*********************************************\n' ...
        'Current error value is: %.2f\n'], ...
        vals.one, vals.two, vals.three, vals.four, vals.five, vals.six, error);

        % Exit condition: if robot lost the line a lot
        % if sum(raw < 300) >= 5
        %     setMotorsToZero(nb);
        %     break;
        % end
    
        % ifelse 이용한 피드백
        if sum(raw(1:5) < 300) == 5 && raw(6) > 300
            nb.setMotor(1, 6);   
            nb.setMotor(2, 12);         
        elseif sum(raw(2:6) < 300) == 5 && raw(1) > 300
            nb.setMotor(1, 12);  
            nb.setMotor(2, 6);
            
        % basic error-based feedback
        elseif abs(error) < 0.25
            nb.setMotor(1, 9);
            nb.setMotor(2, 9);
        elseif error >= 0.25 && error < 0.5
            nb.setMotor(1, 9);
            nb.setMotor(2, 10);
        elseif error >= 0.5 && error < 1
            nb.setMotor(1, 9);
            nb.setMotor(2, 11);
        elseif error >= 1 && error < 2
            nb.setMotor(1, 8);
            nb.setMotor(2, 12);
        elseif error <= -0.25 && error > -0.5
            nb.setMotor(1, 10);
            nb.setMotor(2, 9);
        elseif error <= -0.5 && error > -1
            nb.setMotor(1, 11);
            nb.setMotor(2, 9);
        elseif error <= -1 && error > -2
            nb.setMotor(1, 12);
            nb.setMotor(2, 8);
        else
            disp("ERROR's TOO HIGH!!!");
            setMotorsToZero(nb);
            break;
        end

    end
    
    setMotorsToZero(nb);
end



%% 

% %% REFLECTANCE SENSOR CALIBRATION (BLACK + WHITE) (FOUR)
% % 나중에 위랑 병합해도됨
% 
% nb.initReflectance();  % initAllsensors() 잘 작동하면 이 줄 없애도 됨
% avgVals = zeros(10, 4);
% 
% % Step 1: Black tape calibration
% disp("Place ALL reflectance sensors over BLACK tape.\n");
% input("Press Enter to begin recording...\n");
% 
% for i = 1:10
%     read = nb.reflectanceRead();
%     avgVals(i, :) = [read.one, read.two, read.three, read.four];
% end
% maxVals = mean(avgVals);  % black = high reflectance
% fprintf(['Black tape (MAX) calibration done.\n' ...
%         'Max - one: %.2f, two: %.2f, three: %.2f, four: %.2f\n'], ...
%         maxVals(1), maxVals(2), maxVals(3), maxVals(4));
% 
% % Step 2: White background calibration
% disp("Now move the robot so all sensors are over WHITE background.");
% input("Press Enter to begin recording...");
% 
% for i = 1:10
%     read = nb.reflectanceRead();
%     avgVals(i, :) = [read.one, read.two, read.three, read.four];
% end
% minVals = mean(avgVals);  % white = low reflectance
% fprintf(['White tape (MIN) calibration done.\n' ...
%         'Min - one: %.2f, two: %.2f, three: %.2f, four: %.2f\n'], ...
%         minVals(1), minVals(2), minVals(3), minVals(4));
% 
% 
% % Display results
% fprintf(['\nCalibrated Reflectance Values:\n' ...
%          'Min - one: %.2f, two: %.2f, three: %.2f, four: %.2f\n' ...
%          'Max - one: %.2f, two: %.2f, three: %.2f, four: %.2f\n'], ...
%          minVals(1), minVals(2), minVals(3), minVals(4), ...
%          maxVals(1), maxVals(2), maxVals(3), maxVals(4));
% 
% 
% % ************************************************ End of Initialization
