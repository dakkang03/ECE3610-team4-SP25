%%%%%%%%%%%%%
% ECE 3610
% Spring 2025 Final Project
%%%%%%%%%%%%%

%%%%%%%%%%%%%
% *** Abstract of this code comes here ***
% (Abstract content)
%
% Robot used in this project: 'R8'
%
% Make sure you are in the right folder to run the robot.
% Please double check with the wiring before connecting Arduino to power.
%
%
% ********************************************************************
% 코드 구성
% 1. Initialize + Reflective calibration
% 2. Wand & Select
% 3. Emergency escape & Clear code
% ----------------------------------------
% Main Function using Helper Functions
% Helper Function
% ********************************************************************
%
%
% Lastly modified: 4/14/2025
%%%%%%%%%%%%%

%%%%%%%%%%%%%
% List of Reserved Pins
%
% A0  - Reflectance sensor 1
% A1  - Reflectance sensor 6
% A2
% A3
% A4  - RGB sensor SDA
% A5  - RGB sensor SCL
% A6
% ******************
% D0
% D1
% D2
% D3  - Left Ultrasonic TRIGPPIN
% D4  - Left Ultrasonic ECHOPIN
% D5  - Front Ultrasonic TRIGPIN
% D6  - Do not use it
% D7  - Front Ultrasonic ECHOPIN
% D8  - Reflectance sensor 2
% D9  - RESERVED BY MOTOR CARRIER
% D10 - Reflectance sensor 3
% D11 - Reflectance sensor 4
% D12 - Reflectance sensor 5
% D13
% D14
%
%%%%%%%%%%%%%


%% CONNECT AND INITIALIZE YOUR NANOBOT
%  Remember to replace the first input argument with text corresponding to
%  the correct serial port you found through the Arduino IDE. Note that the
%  clc and clear all will clear your command window and all saved
%  variables!

clc
clear all

nb = nanobot('COM3', 115200, 'serial');


% The following will be initialized
% 1. Two ultrasonic sensors
% 2. RGB color detection sesnor
% 3. Calibration with white/black background (4 reflectance values will
% be read)

% If this function does not work for initializing, please move the raw 
% content of the function here

initAllSensors(nb);

% maxVals = [900, 1000, 900, 1000, 900, 1000];
% minVals = [80, 90, 100, 100, 90, 80];

% Define global variables if needed (not recommended)
%% REFLECTANCE SENSOR CALIBRATION (BLACK + WHITE) (SIX)

nb.initReflectance();  % initAllsensors() 잘 작동하면 이 줄 없애도 됨
avgVals = zeros(10, 6);

% Step 1: Black tape calibration
disp("Place ALL reflectance sensors over BLACK tape.\n");
input("Press Enter to begin recording...\n");

for i = 1:10
    read = nb.reflectanceRead();
    avgVals(i, :) = [read.one, read.two, read.three, read.four, read.five, read.six];
end
maxVals = mean(avgVals);  % black = high reflectance
fprintf(['Black tape (MAX) calibration done.\n' ...
        'Max - one: %.2f, two: %.2f, three: %.2f, four: %.2f, five: %.2f, six: %.2f\n'], ...
        maxVals(1), maxVals(2), maxVals(3), maxVals(4), maxVals(5), maxVals(6));

% Step 2: White background calibration
disp("Now move the robot so all sensors are over WHITE background.");
input("Press Enter to begin recording...");

for i = 1:10
    read = nb.reflectanceRead();
    avgVals(i, :) = [read.one, read.two, read.three, read.four, read.five, read.six];
end
minVals = mean(avgVals);  % white = low reflectance
fprintf(['White background (MIN) calibration done.\n' ...
        'Min - one: %.2f, two: %.2f, three: %.2f, four: %.2f, five: %.2f, six: %.2f\n'], ...
        minVals(1), minVals(2), minVals(3), minVals(4), minVals(5), minVals(6));
% ************************************************ End of Initialization
%% WAND
% initialize variable to track whether we’ve given valid input.
% define list of possible output values, in the order that the network was
% trained on.
% while we haven’t given valid input
	% perform gesture classification as we had done in labs 4 and 5 (outputs
    %  index of classified output according to the output value list)
	% let user know what was gesture was classified as, and ask to verify
	% perform gesture classification again
	% check if the first gesture was verified according to the second gesture.
		% if so, set valid input variable such that we exit the loop on the
        % next iteration.
		% if not, proceed to the next iteration of the loop.
% (Above is the hint from our document)

%Comment: Think we need add the data file as we did in the last intel lab

wand = nanobot('COM5', 115200, 'serial');

% Load CNN model (0 vs 1)
cnnData=load('trainedCNN_01.mat');
myNeuralNetwork_01 = cnnData.myNeuralNetwork_01;
%% Confirmed Gesture Loop
confirmed = false;

while ~confirmed
    gesture1 = recognizeGesture(wand, myNeuralNetwork_01);
    gesture2 = recognizeGesture(wand, myNeuralNetwork_01);

    if gesture1 == gesture2
        disp("Gesture confirmed: " + string(gesture1));
        confirmed = true;
        gesture = gesture1;
    else
        disp("Gestures did not match. Try again.");
    end
end


% EXECUTE BASED ON GESTURE
% When gesture is 0
gesture = 0;

if gesture == 0

    disp("Path 0: LINE → WALL → COLOR");
    
    % Line Following
    % Turn left for the line following track
    nb.setMotor(1, 13);
    pause(0.7);
    while true
        vals = nb.reflectanceRead();
        nb.setMotor(1, 13);
        if (vals.five > 300 || vals.four > 300)
            setMotorsToZero(nb);
            break;
        end
    end
    
    
    % Main line tracking function 
    mainLineFollowing(nb, minVals, maxVals);
    % Finishes at the starting position, the horizontal line now   
    
    disp("END OF MAIN LINE FOLLOWING");
    
    
    disp("여기까지 왔다111111111111111111111111111111111111111111111111111111");
    
    
    setMotorsToZero(nb);
    pause(0.5);
    
    % Should move forward till the next horizontal line
    turnOffLine(nb);
    lineFollowing(nb,minVals, maxVals);
    % Now it should be positioned at the horiz. line right before the
    % wall following
    
    
    disp("여기까지 왔다222222222222222222222222222222222222222222222222222222");
    
    
    % Main wall following function
    wallFollowing(nb, minVals, maxVals);
    
    
    disp("여기까지 왔다333333333333333333333333333333333333333333333333333333");
    
    
    % Turn Right
    nb.setMotor(2, 12);
    pause(0.7);
    while true
        vals = nb.reflectanceRead();
        nb.setMotor(2, 12);
        if (vals.three > 300 || vals.four > 300 || vals.five > 300)
            setMotorsToZero(nb);
            break;
        end
    end
    % Should be on the track of the line
    
    
    lineFollowing(nb, minVals, maxVals);
    
    
    disp("wall following 시작지점, 다시 직진해야해 444444444444444444444444444");
    

    kickMotors(nb);
    turnOffLine(nb);
    lineFollowing(nb,minVals, maxVals);


    disp("여기까지 왔다555555555555555  이제 우회전이야  555555555555555555555");

    
    % Turn right for the last section
    nb.setMotor(2, 12);
    pause(0.7);
    while true
        vals = nb.reflectanceRead();
        nb.setMotor(2, 12);
        if (vals.three > 300 || vals.four > 300 || vals.five > 300)
            setMotorsToZero(nb);
            break;
        end
    end

    % Move forward till the color5 section
    lineFollowing(nb, minVals, maxVals);


    disp("여기까지 왔다 666666666666666666666666 마지막 색깔지점 도착 666666666")


    turnOffLine(nb);
    setMotorsToZero(nb);
    pause(0.3);
    odometry(nb);

% When gesture is 1

elseif gesture == 1

    disp("Path 1: WALL → LINE → COLOR");

    % Turn right for wall following
    nb.setMotor(2, 12);
    pause(0.7);
    while true
        vals = nb.reflectanceRead();
        nb.setMotor(2, 12);
        if (vals.three > 300 || vals.four > 300 || vals.five > 300)
            setMotorsToZero(nb);
            break;
        end
    end

    lineFollowing(nb,minVals, maxVals);
    % Now it should be positioned at the horiz. line right before the
    % wall following



    % Main wall following function
    wallFollowing(nb, minVals, maxVals);

    % Turn Right
    nb.setMotor(2, 12);
    pause(0.7);
    while true
        vals = nb.reflectanceRead();
        nb.setMotor(2, 12);
        if (vals.three > 300 || vals.four > 300 || vals.five > 300)
            setMotorsToZero(nb);
            break;
        end
    end
    % Should be on the track of the line

    lineFollowing(nb, minVals, maxVals);

    kickMotors(nb);
    turnOffLine(nb);
    lineFollowing(nb,minVals, maxVals);
    pause(0.5);

    % Should be at the starting point

    kickMotors(nb);
    turnOffLine(nb);

    mainLineFollowing(nb, minVals, maxVals);
    pause(1);



    % Now heading to odometry
    nb.setMotor(1, 13);
    pause(0.7);
    while true
        vals = nb.reflectanceRead();
        nb.setMotor(1, 13);
        if (vals.five > 300 || vals.four > 300)
            setMotorsToZero(nb);
            break;
        end
    end

    lineFollowing(nb, minVals, maxVals);

    turnOffLine(nb);
    setMotorsToZero(nb);
    pause(0.3);
    odometry(nb);

end

% ****************************************************** End of Main Code
%% QUICK CONNECT AND INITIALIZE YOUR NANOBOT
%  Remember to replace the first input argument with text corresponding to
%  the correct serial port you found through the Arduino IDE. Note that the
%  clc and clear all will clear your command window and all saved
%  variables!
clc
clear all
nb = nanobot('COM3', 115200, 'serial');
initAllSensors(nb);
%% CODE TEST SECTION
% Currently used for testing functions & helper functions
% Before running this main section, please initialize everything on the very
% top section

%===============================================TEST PID SENSOR
% while true
%     vals = nb.reflectanceRead();
%     raw = [vals.one, vals.two, vals.three, vals.four, vals.five, vals.six];
%     calibrated = zeros(1, 6);
% 
%     % Normalize reflectance values
%     for i = 1:6
%         calibrated(i) = (raw(i) - minVals(i)) / (maxVals(i) - minVals(i));
%         calibrated(i) = max(0, min(1, calibrated(i)));  % Clamp between 0 and 1
%     end
% 
%     % Compute weighted error: use your lab formula
%     error = calibrated(1)*(-3) + calibrated(2)*(-2) + calibrated(3)*(-1) + calibrated(4)*(1)+calibrated(5)*(2)+calibrated(6)*(3);
% 
% fprintf(['Current reflectance read values are\n' ...
%         'one: %.2f, two: %.2f, three: %.2f, four: %.2f\n, five: %.2f\n, six: %.2f\n' ...
%         '*********************************************\n' ...
%         'Current error value is: %.2f\n'], ...
%         vals.one, vals.two, vals.three, vals.four, vals.five, vals.six, error);
% 
% end

% TODO: *************************************************************
% FOR MONDAY, TEST THE lineFollowing FUNCTION AND TURN RIGHT/LEFT
% TEST THE WALL FOLLOWING, FINISH IT
% TEST THE WAND AND SEE IF IT's GOING TO THE RIGHT IF/ELSE STATEMENT
% *******************************************************************


% lineFollowing(nb, minVals, maxVals);
% setMotorsToZero(nb);
% pause(0.3);
% turnOffLine(nb);
% setMotorsToZero(nb);
% pause(0.3);
% odometry(nb);





% nb.setMotor(1, 13);
% nb.setMotor(2, -12);
% 
% pause(1.5);
% 
% nb.setMotor(1, -13);
% nb.setMotor(2, 12);
% 
% pause(1.5)
% 
% setMotorsToZero(nb);

% while true
%     detectDark = allDark(nb);
%     if detectDark == 0
%         % Fix the 'lineFollowing' function for the robot to go through this section
%         nb.setMotor(1, 10);
%         nb.setMotor(2, 10);
%     elseif detectDark == 1
%         % Make a 180 degree turn
%         turnTillLine(nb);
%         break;
%     end
% end

% mainLineFollowing(nb, minVals, maxVals);
% initAllSensors(nb);
    % nb.setMotor(1, 13);
    % pause(0.5);
    % while true
    %     vals = nb.reflectanceRead();
    %     nb.setMotor(1, 13);
    %     if (vals.five > 300 || vals.four > 300)
    %         setMotorsToZero(nb);
    %         break;
    %     end
    % end

% while true
%     vals = nb.reflectanceRead();
%     fprintf(['Current reflectance read values are\n' ...
%     'one: %.2f, two: %.2f, three: %.2f, four: %.2f, five: %.2f\n, six: %.2f\n'], ...
%     vals.one, vals.two, vals.three, vals.four, vals.five, vals.six);
% end

% setMotorsToZero(nb);

% wallFollowing(nb, minVals, maxVals);
% turnRightforWall(nb);
% % disp("Starting WALL FOLLOWING...");
% % 

% % % 1. 벽까지 접근
% % approachWall(nb, minVals, maxVals);
% % 
% % % 2. 오른쪽으로 90도 돌기 (중립 조향)   
% % while true
% %     leftDistance = nb.ultrasonicRead1();
% %     fprintf("Current left distance is: %.2f\n", leftDistance);
% %     if leftDistance < 300 && leftDistance > 200
% %         setMotorsToZero(nb);
% %         break;
% %     else
% %         nb.setMotor(1, -11.5);
% %         nb.setMotor(2, 11.5);
% %     end
% % end
% % 
% % % 3. 전진 준비
% % kickMotors(nb);
% % nb.setMotor(1, 9);
% % nb.setMotor(2, 9);
% % pause(0.1);
% % 
% % % 4. 벽 따라가기 시작
% % while true
% %     leftDistance = nb.ultrasonicRead1();
% %     frontDistance = nb.ultrasonicRead2();
% %     detectDark = allDark(nb);                % 반사센서 검정 판독
% % 
% %     fprintf("Left distance: %.2f mm\n", leftDistance);
% % 
% %     if detectDark == 1
% %         setMotorsToZero(nb);
% %         % turnRight90(nb);
% %         break;
% % 
% %     elseif leftDistance > 600
% %         nb.setMotor(1, 11);
% %         nb.setMotor(2, -11);
% %         if frontDistance < 800
% %             turnRight90(nb);
% %         end
% % 
% %     elseif leftDistance > 300 && leftDistance <= 600
% %         disp("Too far from wall — adjusting LEFT");
% %         % kickMotors(nb);
% %         nb.setMotor(1, 10);  % 오른쪽 바퀴 빠르게
% %         nb.setMotor(2, 8);   % 왼쪽 바퀴 느리게
% %         % pause(0.15);
% % 
% %     elseif leftDistance < 220
% %         disp("Too close to wall — adjusting RIGHT");
% %         % kickMotors(nb);
% %         nb.setMotor(1, 8);   % 오른쪽 바퀴 느리게
% %         nb.setMotor(2, 10);  % 왼쪽 바퀴 빠르게
% % 
% %     else
% %         % 정면 유지
% %         nb.setMotor(1, 9);
% %         nb.setMotor(2, 9);
% %     end
% % 
% % end
% odometry(nb);
% mainLineFollowing(nb, minVals, maxVals);
% colorDetection(nb);
% % Test helper functions
% turnRight90(nb);
% % e90(nb);
% turnLeft45(nb);
% turnRight45(nb);
% lineFollowing(nb, minVals, maxVals);
% turnTillLine(nb);
% attemptCenter();
% turnOffLine();
% kickMotors(nb);
% approachWall(nb);
% isitDark = allDark(nb);
% nb.setMotor(1, 20);
% nb.setMotor(2, 20);
% setMotorsToZero(nb);

% while true
%     detectDark = allDark(nb);
%     nb.setMotor(1, 10);
%     nb.setMotor(2, 10);
%     if(detectDark == 1)
%         setMotorsToZero(nb);
%         break;
%     end
% end

% % Test WHILE LOOPS here!

% while true
%     front = nb.ultrasonicRead2();
%     fprintf('Current front value is:%.2f\n', front);
% end

% % All dark test area
% result = allDark(nb);
% fprintf(['allDark value is %.2f\n'], result);


% % WALL FOLLOWING - TEST
% % Use this section to record the reading at different distances
% while(true)
%     %Take a single ultrasonic reading
%     front = nb.ultrasonicRead1();
%     left = nb.ultrasonicRead2();
%     fprintf('Front dist = %0.0f   Left dist = %0.0f\n', front, left);
%     pause(0.5); % adjust me if you want faster or slower samples
% end


%% EMERGENCY MOTOR SHUT OFF
% If this section doesn't turn off the motors, turn off the power switch 
% on your motor carrier board.

% Clear motors
setMotorsToZero(nb);
%% X. DISCONNECT
%  Clears the workspace and command window, then
%  disconnects from the nanobot, freeing up the serial port.

clc
delete(nb);
clear('nb');
clear all
%% Main Functions

% 1. Main Line Following Function

function mainLineFollowing(nb, minVals, maxVals)
    disp("Starting LINE FOLLOWING...");
    nb.initReflectance();

    % When detection is on line, keep follow the line
    % When detection is on the horizontal black line, turn 180 degrees
    while true
        % read = nb.reflectanceRead();
        % readings = [read.one, read.two, read.three, read.four, read.five, read.six];

        detectDark = allDark(nb);
        if detectDark == 0
            % Fix the 'lineFollowing' function for the robot to go through this section
            lineFollowing(nb, minVals, maxVals);
        else
            % Make a 180 degree turn
            disp("REACHED END OF THE LINE, NOW TURNING BACK...");
            turnTillLine(nb);
            break;
        end
    end

    % Now go back to the beginning
    while true
        detectDark = allDark(nb);
        if detectDark == 0
            % Fix the 'lineFollowing' function for the robot to go through this section
            lineFollowing(nb, minVals, maxVals);
        else
            disp("NOW THE ROBOT SHOULD BE BACK AT THE BEGINNING POINT!!!!!!!!!!!");
            setMotorsToZero(nb);
            
            break;
        end
    end

end


% 2. Wall Following Fucntion

% 코드가 너무 복잡하게 느껴지면 이렇게 생각해봐도 될 것 같음
% 검정 가로선 만남 -> 정렬 -> 검정 가로선 벗어나기
% 이후 벽앞까지 도달
% 90도 회전
% 직진을 함, 근데 어느정도 좌측 울트라소닉이 멀어지면 왼쪽으로 일정각도 움직이기
% 다시 직진, 멀어지면 왼쪽회전 반복
% 마지막에 검정줄 감지할때까지 반복
% 검정 줄 감지하면 90도 오른쪽 돌기
% 라인 디텍션

% (Hacky solution)
% Move forward while reading sensors
	% If reflectance is all black, exit loop
	% if the side ultrasonic reading exceeds a certain value
		% turn by a specified amount (or turn slowly, reading the ultrasonic
        % until you read a new value greater than or equal to the current 
        % exceeded value), then proceed

function wallFollowing(nb, minVals, maxVals)
    disp("Starting WALL FOLLOWING...");

    % 1. 벽까지 접근
    approachWall(nb, minVals, maxVals);
    
    % 2. 오른쪽으로 90도 돌기 (중립 조향)   
    while true
        leftDistance = nb.ultrasonicRead1();
        fprintf("Current left distance is: %.2f\n", leftDistance);
        if leftDistance < 300 && leftDistance > 200
            setMotorsToZero(nb);
            break;
        else
            nb.setMotor(1, -11.5);
            nb.setMotor(2, 11.5);
        end
    end
   
    
    % 3. 벽 따라가기 시작
    while true
        leftDistance = nb.ultrasonicRead1();
        detectDark = allDark(nb);                % 반사센서 검정 판독
    
        fprintf("Left distance: %.2f mm\n", leftDistance);
    
        if detectDark == 1
            setMotorsToZero(nb);
            % turnRight90(nb);
            break;
    
        elseif leftDistance > 700
            nb.setMotor(1, 12);
            nb.setMotor(2, -11);
            % if frontDistance < 1200
            %     turnRight45(nb);
            % end
    
        elseif leftDistance > 300 && leftDistance <= 700 || leftDistance == 0
            disp("Too far from wall — adjusting LEFT");
            % kickMotors(nb);
            nb.setMotor(1, 10.9);  % 오른쪽 바퀴 빠르게
            nb.setMotor(2, 8.9);   % 왼쪽 바퀴 느리게
            % pause(0.15);
    
        elseif leftDistance < 175
            disp("Too close to wall — adjusting RIGHT");
            % kickMotors(nb);
            nb.setMotor(1, 8.5);   % 오른쪽 바퀴 느리게
            nb.setMotor(2, 10);  % 왼쪽 바퀴 빠르게
    
        else
            % 정면 유지
            nb.setMotor(1, 10.5);
            nb.setMotor(2, 9);
        end
    
    end

end



% 3. Odometry Function
% Set up PID loop
	% Using measurements of wheel geometry, calculate the needed encoder 
    % counts that each motor needs to go.
	% Define a default speed for the robot to move at.
	% Calculate the error as being the difference between the motor encoder 
    % rates (either countspersec or counts divided by a measured dt).
	% Keep track of the total number of encoder counts for one or both 
    % motors and exit the loop and stop the motors once you reach the 
    % number of encoder counts needed to travel a certain distance.
		% Alternatively, you could just drive and continue until another 
        % condition is met (e.g. the RGB sensor reads red)
function odometry(nb)
    disp("Starting COLOR DETECTION...");
    
    nb.initColor();  % Color sensor initialization

    values = nb.colorRead();
    red = values.red;
    green = values.green;
    blue = values.blue;

    fprintf('Initial RGB - R: %.2f, G: %.2f, B: %.2f\n', red, green, blue);

    % If RED
    if red > green && red > blue
        kickMotors(nb);
        val = 0;
        val = val + abs(nb.encoderRead(1).counts);
        turnLeft45(nb);

        kickMotors(nb);
        nb.setMotor(1,11);
        nb.setMotor(2,10);
        pause(0.75);
        
        while true
            colorConfirm = nb.colorRead();
            confirmRed = colorConfirm.red;
            nb.setMotor(1,10.8);
            nb.setMotor(2,10);
            
            if abs(confirmRed - red) < 10
                kickMotors(nb);
                nb.setMotor(1,10.8);
                nb.setMotor(2,10);
                pause(0.5);
                
                setMotorsToZero(nb);
                disp("Confirmed RED target.");
                break;
            end
        end
    % If BLUE
    elseif blue > red
        kickMotors(nb);
        val = 0;
        val = val + abs(nb.encoderRead(2).counts);
        turnRight45(nb);

        kickMotors(nb);
        nb.setMotor(1,11);
        nb.setMotor(2,10);
        pause(0.75);

        while true
            colorConfirm = nb.colorRead();
            confirmBlue = colorConfirm.blue;
            nb.setMotor(1,10.8);
            nb.setMotor(2,10);
            
            if abs(confirmBlue - blue) < 10
                kickMotors(nb);
                nb.setMotor(1,10.8);
                nb.setMotor(2,10);
                pause(0.5);

                setMotorsToZero(nb);
                disp("Confirmed Blue target.");
                break;
            end
        end
    else
        disp("Could not confidently detect RED or BLUE.");
    end
end


%% Helper Functions
% Need to fill out these functions
% 한국어 설명: 아래 함수들은 메인 함수들을 위해 도움을 줄 수 있는 간략한 함수들임

% 조금 오른쪽으로 기울어져서 간다. 
function lineFollowing(nb, minVals, maxVals)
    disp("Starting LINE FOLLOWING...");

    while true

        vals = nb.reflectanceRead();
        raw = [vals.one, vals.two, vals.three, vals.four, vals.five, vals.six];
        calibrated = zeros(1, 6);

        detectDark = allDark(nb);

        % Normalize reflectance values
        for i = 1:6
            calibrated(i) = (raw(i) - minVals(i)) / (maxVals(i) - minVals(i));
            calibrated(i) = max(0, min(1, calibrated(i)));  % Clamp between 0 and 1
        end
    
        % Compute weighted error: use your lab formula
        error = calibrated(1)*(-3) + calibrated(2)*(-2) + calibrated(3)*(-1) + calibrated(4)*(1)+calibrated(5)*(2)+calibrated(6)*(3);
    
        % fprintf(['Current reflectance read values are\n' ...
        % 'one: %.2f, two: %.2f, three: %.2f, four: %.2f, five: %.2f\n, six: %.2f\n' ...
        % '*********************************************\n' ...
        % 'Current error value is: %.2f\n'], ...
        % vals.one, vals.two, vals.three, vals.four, vals.five, vals.six, error);

        if detectDark == 1
            setMotorsToZero(nb);
            disp("검정색 감지됨. line following 끝!!!")
            break;
        

        % Exit condition: if robot lost the line a lot
        elseif sum(raw < 300) == 6
            disp("OUT OF TRACK!!!");
            nb.setMotor(1, -12);
            nb.setMotor(2, -12);
            pause(0.3);
            break;
        

        % ifelse 이용한 피드백
        elseif sum(raw(1:5) < 300) == 5 && raw(6) > 300
            nb.setMotor(1, 0);   
            nb.setMotor(2, 10.5);         
        elseif sum(raw(2:6) < 300) == 5 && raw(1) > 300
            nb.setMotor(1, 10.5);  
            nb.setMotor(2, 0);
            
        % basic error-based feedback
        elseif abs(error) < 0.25
            nb.setMotor(1, 10);
            nb.setMotor(2, 9);

        elseif error >= 0.25 && error < 0.5
            nb.setMotor(1, 9.8);
            nb.setMotor(2, 10);
        elseif error >= 0.5 && error < 1
            nb.setMotor(1, 9);
            nb.setMotor(2, 10.5);
        elseif error >= 1 && error < 7
            nb.setMotor(1, 8.5);
            nb.setMotor(2, 12);

        elseif error <= -0.25 && error > -0.5
            nb.setMotor(1, 10.9);
            nb.setMotor(2, 9);
        elseif error <= -0.5 && error > -1
            nb.setMotor(1, 11.5);
            nb.setMotor(2, 8.4);
        elseif error <= -1 && error > -7
            nb.setMotor(1, 12.5);
            nb.setMotor(2, 8);
        else
            disp("ERROR's TOO HIGH!!!");
            setMotorsToZero(nb);
            break;
        end

    end
    
    setMotorsToZero(nb);
end

function lineFollowingForWall(nb, minVals, maxVals)
    disp("Starting LINE FOLLOWING...");
   
    while true
        % For the approach to the wall
        front = nb.ultrasonicRead2();
        tragetDistance = 330;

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
    
        % fprintf(['Current reflectance read values are\n' ...
        % 'one: %.2f, two: %.2f, three: %.2f, four: %.2f\n, five: %.2f\n, six: %.2f\n' ...
        % '*********************************************\n' ...
        % 'Current error value is: %.2f\n'], ...
        % vals.one, vals.two, vals.three, vals.four, vals.five, vals.six, error);

        % Exit condition: if robot lost the line a lot
        % if sum(raw < 300) == 6
        %     disp("OUT OF TRACK!!!");
        %     setMotorsToZero(nb);
        %     break;
        % end
    
        % ifelse 이용한 피드백
        % The first if statement is for the line approach
        % Other statements are the same as original lineFollowing
        if front < tragetDistance
            setMotorsToZero(nb);
            break;

        elseif sum(raw(1:5) < 300) == 5 && raw(6) > 300
            nb.setMotor(1, 0);   
            nb.setMotor(2, 10.5);         
        elseif sum(raw(2:6) < 300) == 5 && raw(1) > 300
            nb.setMotor(1, 11);  
            nb.setMotor(2, 0);
            
        % basic error-based feedback
        elseif abs(error) < 0.25
            nb.setMotor(1, 10);
            nb.setMotor(2, 9);

        elseif error >= 0.25 && error < 0.5
            nb.setMotor(1, 9.8);
            nb.setMotor(2, 10);
        elseif error >= 0.5 && error < 1
            nb.setMotor(1, 9);
            nb.setMotor(2, 10.5);
        elseif error >= 1 && error < 7
            nb.setMotor(1, 8.5);
            nb.setMotor(2, 12);

        elseif error <= -0.25 && error > -0.5
            nb.setMotor(1, 10.9);
            nb.setMotor(2, 9);
        elseif error <= -0.5 && error > -1
            nb.setMotor(1, 11.5);
            nb.setMotor(2, 8.4);
        elseif error <= -1 && error > -7
            nb.setMotor(1, 12.5);
            nb.setMotor(2, 8);
        else
            disp("ERROR's TOO HIGH!!!");
            setMotorsToZero(nb);
            break;
        end

    end
    
    setMotorsToZero(nb);
end


% Test these codes if other turn90s do not work
% function turnLeft90(nb)
%     nb.setMotor(1, 13);      % Test the speed
%     nb.setMotor(2, 0);   
%     pause(1.5);               % Test the pause time
%     setMotorsToZero(nb);
% end
% 
% function turnRight90(nb)
%     nb.setMotor(1, 0);      % Test the speed 
%     nb.setMotor(2, 13);      
%     pause(1);               % Test the pause time
%     setMotorsToZero(nb);
% end

function turnLeft90(nb)
    disp("Turning LEFT 90°");
    targetDelta = -10;  % 실험값
    start = nb.encoderRead(1).count;

    nb.setMotor(1, 12);
    nb.setMotor(2, 0);

    while true
        delta = nb.encoderRead(1).count - start;
        disp(delta);
        if delta >= targetDelta
            break;
        end
    end

    setMotorsToZero(nb);
    pause(0.3);
end

function turnRight90(nb)
    disp("Turning RIGHT 90°");
    targetDelta = -10;  % 실험값
    start = nb.encoderRead(2).counts;

    nb.setMotor(1, 0);
    nb.setMotor(2, 12);

    while true
        delta = nb.encoderRead(2).counts - start;
        disp(delta);
        if delta >= targetDelta
            break;
        end
    end

    setMotorsToZero(nb);
    pause(0.3);
end

function turnLeft45(nb)
    disp("Turning LEFT 45°");
    targetDelta = 600;  % 실험 기반으로 튜닝 (약 45도)
    nb.setMotor(1, 12);
    nb.setMotor(2, 0);  % 느린 속도 추천
    val = 0;
    while true
        val = val + abs(nb.encoderRead(1).counts);
        delta = val;
        disp(val);
        if delta >= targetDelta
            break;
        end
    end

    setMotorsToZero(nb);
    pause(0.3);  % 안정화
end

function turnRight45(nb)
    disp("Turning RIGHT 45°");
    targetDelta = 600;  % 실험 기반으로 튜닝 (약 45도)
    nb.setMotor(1, 0);
    nb.setMotor(2, 12);  % 느린 속도 추천
    val = 0;
    while true
        val = val + nb.encoderRead(2).counts;
        delta = val;
        disp(val);
        if delta >= targetDelta
            break;
        end
    end


    setMotorsToZero(nb);
    pause(0.3);  % 안정화
end

%=========================================================================%

% initAllSensors(): an all-in-one function to initialize the needed
% sensors that you can run once at the start of your program.
function initAllSensors(nb)

    % Probably add this if needed, 초반에 initial 하는거 다 없앨 수 있음
    % 일단은 위에 section에서 다 설정하고, 그 뒤에 이 함수 채우기

    % Initialization of reflectance sensor
    % Threshold of white area is currently 200, fix if needed
    nb.initReflectance();

    % Initialization of ultrasonic sensors
    nb.initUltrasonic1('D3','D4');
    nb.initUltrasonic2('D5','D7');

    % Initialization of RGB sensor
    nb.initColor();
    
end


%  turnTillLine(): turns in place (center of mass doesn’t move) until 
% the reflectance sensor reads a line detected condition.
function turnTillLine(nb)
    nb.initReflectance();
    threshold = 300;    % Adjust threshold as needed
    nb.setMotor(1, 11);
    nb.setMotor(2, -10);
    pause(1);
    while true
        vals = nb.reflectanceRead();
        % readings = [vals.one, vals.two, vals.three, vals.four];
      
        if (vals.three > threshold || vals.four > threshold)
            break;
        end
  
        % Rotate in place by driving wheels in opposite directions
        nb.setMotor(1, 13);  % ex) -50
        nb.setMotor(2, -12);  % ex) 50
    end
    setMotorsToZero(nb);
end


% %  attemptCenter(): once a line is detected under the reflectance 
% % array, kicks the motors before setting them to zero and looping 
% % to slowly center the array on the line.

% % 가로줄을 감지 후, 출발하기전에 정비하는 느낌
% % 이것도 쓰일진 모르겠음

% function attemptCenter(nb)
%     threshold = '?';    % Adjust threshold as needed
    
%     % allDark 헬퍼 함수 되는지 확인하고 대체
%     while true
%         vals = nb.reflectanceRead();
%         readings = [vals.one, vals.two, vals.three, vals.four];
  
%         if any(readings < threshold)
%             kickMotors();  % Kick to help settle on line
%             break;
%         else
%             nb.setMotor(1, '?');  % ← rotate to search for line, fill after testing
%             nb.setMotor(2, '?');  % ← rotate to search for line, fill after testing
%         end
%     end
% end


%  turnOffLine(): moves the reflectance array off of a line or bar
% by turning in place by a certain amount or for a certain time.

% 가로줄을 감지했을때 센서들이 이미 다 검정색위에 있음
% 이상태를 벗어나기 위한 함수임

function turnOffLine(nb)
    % 벗어나기 위해 앞으로가야함, 모터 속도 설정
    nb.setMotor(1, 10.8);
    nb.setMotor(2, 9);
    % 몇초동안 갈지 설정, 테스트해봐야함
    pause(0.3);
    % 모터정지, 여기서 reflectance array가 가로줄에서 벗어나야함
    setMotorsToZero(nb);
end


%  kickMotors(): briefly sets the motors to a high duty cycle before 
% returning to modify the duty cycle in a function that calls it. 
% Helps to break the static friction of the gearbox so that the motor 
% can operate at lower duty cycles.

% 이 함수는 모터를 정렬하기 위한 함수임
% 과하면은 튀어나가므로 속도를 굉장히 짧게 가져가야함
% 아마 안쓰일듯...?
function kickMotors(nb)
    nb.setMotor(1, 15);    % ← 테스트 해보고 높은값 넣기
    nb.setMotor(2, 15);  
    pause(0.005);            % 0.03초동안 순간적으로 빠르게 모터 가동
end


%  approachWall(): drives in a straight line until the front 
% ultrasonic sensor reads below a certain value.
function approachWall(nb, minVals, maxVals)
    targetDistance = 330;  % 조금 더 줄여보기

    kickMotors(nb);

    while true
        front = nb.ultrasonicRead2();
        %         fprintf('front dist = %0.0f' ,front);

        % Uncomment this if you need to debug
        % fprintf('Current front value is:%.2f\n', front);
        if front <= targetDistance
            setMotorsToZero(nb);
            break;  % When wall reached
        else
            lineFollowingForWall(nb, minVals, maxVals)
        end
  
        pause(0.05); % Might not need this
    end
end


%  allDark(): checks the reflectance array values to see if all of
% the values are above the threshold needed to classify as “dark.”
% Returns true/false.

function result = allDark(nb)
    nb.initReflectance();
    read = nb.reflectanceRead();
    readings = [read.one, read.two, read.three, read.four, read.five, read.six];

    % % if all readings are black, then return 1
    darkCount = sum(readings > 300);
    if darkCount > 5
        result = 1;
    else
        result = 0;
    end
end


%  setMotorsToZero(): sets the motors on the robot to 0% duty cycle
function setMotorsToZero(nb)
    nb.setMotor(1, 0);
    nb.setMotor(2, 0);
end


% wand gesture function
% recognizeGesture - Records a gesture and returns predicted digit (0~9)
% wand  - wand-connected nanobot object
% model - trained CNN model (e.g., myNeuralNetwork)
function gesture = recognizeGesture(wand, model)

    countdown("Gesture begins in", 3);
    wand.ledWrite(1);
    disp("Please make your gesture...");

    numreads = 150;
    vals = zeros(3, numreads);
    for i = 1:numreads
        val = wand.accelRead();
        vals(1,i) = val.x;
        vals(2,i) = val.y;
        vals(3,i) = val.z;
    end
    wand.ledWrite(0);

    % Format and predict
    xTestLive = zeros(3,150,1,1);
    xTestLive(:,:,1,1) = vals;
    prediction = classify(model, xTestLive);
    gesture = double(string(prediction));

    disp("Predicted gesture: " + string(gesture));
end
