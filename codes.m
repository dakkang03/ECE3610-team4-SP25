% Put this to the TEST CODE SECTION

fprintf(['White tape (MIN) calibration done.\n' ...
        'Min - one: %.2f, two: %.2f, three: %.2f, four: %.2f\n'], ...
        minVals(1), minVals(2), minVals(3), minVals(4));


while true
    vals = nb.reflectanceRead();
    raw = [vals.one, vals.two, vals.three, vals.four];
    calibrated = zeros(1, 4);

    % Normalize reflectance values
    for i = 1:4
        calibrated(i) = (raw(i) - minVals(i)) / (maxVals(i) - minVals(i));
        calibrated(i) = max(0, min(1, calibrated(i)));  % Clamp between 0 and 1
    end

    % Compute weighted error: use your lab formula
    error = calibrated(1)*(-3) + calibrated(2)*(-1) + calibrated(3)*(1) + calibrated(4)*(3);

fprintf(['Current reflectance read values are\n' ...
        'one: %.2f, two: %.2f, three: %.2f, four: %.2f\n' ...
        '*********************************************\n' ...
        'Current error value is: %.2f\n'], ...
        vals(1), vals(2), vals(3), vals(4), error);

end








% lineFollowing Code
function lineFollowing(nb, minVals, maxVals)
    disp("Starting LINE FOLLOWING...");
    nb.initReflectance();
    threshold = 300;            % Reflectance 'dark' threshold (optional)
                                % Threshold 값 글로벌로 할지 고민
    leftBaseSpeed = 12;         % Base speed for both motors (e.g., 40~60)
    rightBaseSpeed = 10;
    offset = 1;                 % Speed offset to adjust for turning
    
    while true
        vals = nb.reflectanceRead();
        raw = [vals.one, vals.two, vals.three, vals.four];
        calibrated = zeros(1, 4);
    
        % Normalize reflectance values
        for i = 1:4
            calibrated(i) = (raw(i) - minVals(i)) / (maxVals(i) - minVals(i));
            calibrated(i) = max(0, min(1, calibrated(i)));  % Clamp between 0 and 1
        end
    
        % Compute weighted error: use your lab formula
        error = calibrated(1)*(-3) + calibrated(2)*(-1) + calibrated(3)*(1) + calibrated(4)*(3);
    
        % Exit condition: if robot lost the line completely (all sensors read high)
        % 만약 벗어나면 어떻게해볼지 고민.
        if all(raw < 300)  % allDark 사용 고려
            break;
        end
    
        % ifelse 이용한 피드백
        % 테스트해보면서 조건문 고치기
        if abs(error) < 0.5
        % Near center: go straight
        nb.setMotor(1, leftBaseSpeed);
        nb.setMotor(2, rightBaseSpeed);
        elseif error < 0
        % Robot is veering left → turn right slightly
        nb.setMotor(1, leftBaseSpeed + offset);  % Left motor faster
        nb.setMotor(2, rightBaseSpeed - offset);  % Right motor slower
        else
        % Robot is veering right → turn left slightly
        nb.setMotor(1, leftBaseSpeed - offset);
        nb.setMotor(2, rightBaseSpeed + offset);
        end
    
        pause(0.01);  % Small loop delay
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
