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
% Lastly modified: 4/8/2025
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
% D3  - Front Ultrasonic TRIGPPIN
% D4  - Front Ultrasonic ECHOPIN
% D5  - Left Ultrasonic TRIGPIN
% D6  - Do not use it
% D7  - Left Ultrasonic ECHOPIN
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

nb.initAllSensors(nb);


% Define global variables if needed (not recommended)


%% LINE FOLLOWING - MIN REFLECTANCE VALUE CALIBRATION (white background)
% First initialize the reflectance array.
nb.initReflectance();

%Average a few values 
avgVals = zeros(10, 4);
for i = 1:10
    read = nb.reflectanceRead();
    avgVals(i, 1) = read.one;
    avgVals(i, 2) = read.two;
    avgVals(i, 3) = read.three;
    avgVals(i, 4) = read.four;
end
minVals = [mean(avgVals(:,1)), mean(avgVals(:,2)), mean(avgVals(:,3)), ...
    mean(avgVals(:,4))];

fprintf(['Min Reflectance - one: %.2f, two: %.2f, three: %.2f ' ...
    'four: %.2f\n'], minVals(1), minVals(2), minVals(3), minVals(4));


%% LINE FOLLOWING - MAX REFLECTANCE VALUE CALIBRATION (all sensors over black tape)
% First initialize the reflectance array.
nb.initReflectance();

%Average a few values 
avgVals = zeros(10, 4);
for i = 1:10
    read = nb.reflectanceRead();
    avgVals(i, 1) = read.one;
    avgVals(i, 2) = read.two;
    avgVals(i, 3) = read.three;
    avgVals(i, 4) = read.four;
end
maxVals = [mean(avgVals(:,1)), mean(avgVals(:,2)), mean(avgVals(:,3)), ...
    mean(avgVals(:,4))];

fprintf(['Max Reflectance - one: %.2f, two: %.2f, three: %.2f ' ...
    'four: %.2f\n'], maxVals(1), maxVals(2), maxVals(3), maxVals(4));



% ************************************************************************
% ************************************************ End of Initialization

%% WAND

%Comment: Think we need add the data file as we did in the last intel lab

nb.ledWrite(0);  % LED off initially

% GESTURE RECORDING
countdown("Gesture begins in", 3);  % Countdown to prepare user

wand.ledWrite(1);  % Turn on LED to indicate recording started
disp("Make your gesture");

numreads = 150;  % Number of samples (2 sec)
vals = zeros(3, numreads);
for i = 1:numreads
    val = wand.accelRead();
    vals(1,i) = val.x;
    vals(2,i) = val.y;
    vals(3,i) = val.z;
end
wand.ledWrite(0);  % Turn off LED to indicate recording ended

% Format data
data = [vals(1,:); vals(2,:); vals(3,:)]';

% FEATURE EXTRACTION
mean_x = mean(abs(data(:,1)));
mean_y = mean(abs(data(:,2)));
mean_z = mean(abs(data(:,3)));
std_x  = std(data(:,1));
std_y  = std(data(:,2));
std_z  = std(data(:,3));

% GESTURE CLASSIFICATION
if mean_x >= 0.1 && std_z > 0.25
    label = 0;
elseif mean_x >= 0.0518 && std_y >= 0.1041 && mean_z < 1.0036
    label = 1;
else
    label = -1;  % Unknown gesture
end

% DISPLAY RESULT
disp("Gesture classification result:");
if label ~= -1
    disp("Recognized gesture: " + string(label));
else
    disp("Could not recognize the gesture.");
end

%% REFLECTANCE CALIBRATION
[minVals, maxVals] = calibrateReflectance(nb);

%% EXECUTE BASED ON GESTURE
if gesture == 0
    disp("Path 0: LINE → WALL → COLOR → HOME");
    lineFollowing(nb, minVals, maxVals);
    wallFollowing(nb);
elseif gesture == 1
    disp("Path 1: WALL → LINE → COLOR → HOME");
    wallFollowing(nb);
    lineFollowing(nb, minVals, maxVals);
end


% ************************************************************************
% ****************************************************** End of Wand Code


%% LINE FOLLOWING - TEST - STRAIGHT
% 
% mOffScale = 1.15; % Start with 1 so both motors have same duty cycle.
% 
% % The base duty cycle "speed" you wish to travel 
% % (recommended values are 9 or 10)
% motorBaseSpeed = 9;
% 
% % Set the duty cycle of each motor
% m1Duty = mOffScale * motorBaseSpeed;
% m1Duty = motorBaseSpeed;
% 
% tic
% % It can be helpful to initialize your motors to a fixed higher duty cycle
% % for a very brief moment, just to overcome the gearbox force of static
% % friction so that lower duty cycles don't stall out at the start.
% % (recommendation: ~10, with mOffScale if needed)
% nb.setMotor(1, mOffScale * 10);
% nb.setMotor(2, 10);
% pause(0.03);
% tic;
% while toc < 3
%     nb.setMotor(1, mOffScale * motorBaseSpeed);
%     nb.setMotor(2, motorBaseSpeed);
% end
% nb.setMotor(1, 0);
% nb.setMotor(2, 0);

%% LINE FOLLOWING - MIN REFLECTANCE VALUE CALIBRATION (white background)
% First initialize the reflectance array.
nb.initReflectance();

%Average a few values 
avgVals = zeros(10, 4);
for i = 1:10
    read = nb.reflectanceRead();
    avgVals(i, 1) = read.one;
    avgVals(i, 2) = read.two;
    avgVals(i, 3) = read.three;
    avgVals(i, 4) = read.four;
end
minVals = [mean(avgVals(:,1)), mean(avgVals(:,2)), mean(avgVals(:,3)), ...
    mean(avgVals(:,4))];

fprintf(['Min Reflectance - one: %.2f, two: %.2f, three: %.2f ' ...
    'four: %.2f\n'], minVals(1), minVals(2), minVals(3), minVals(4));


%% LINE FOLLOWING - MAX REFLECTANCE VALUE CALIBRATION (all sensors over black tape)
% First initialize the reflectance array.
nb.initReflectance();

%Average a few values 
avgVals = zeros(10, 4);
for i = 1:10
    read = nb.reflectanceRead();
    avgVals(i, 1) = read.one;
    avgVals(i, 2) = read.two;
    avgVals(i, 3) = read.three;
    avgVals(i, 4) = read.four;
end
maxVals = [mean(avgVals(:,1)), mean(avgVals(:,2)), mean(avgVals(:,3)), ...
    mean(avgVals(:,4))];

fprintf(['Max Reflectance - one: %.2f, two: %.2f, three: %.2f ' ...
    'four: %.2f\n'], maxVals(1), maxVals(2), maxVals(3), maxVals(4));


%% LINE FOLLOWING - PID LOOP
%**************************************************************************
%**************************************************************************

% 이부분 나중에 없애도 될 것 같음

% Though PID tuning can be tedious and frustrating at times, the payoff is
% often worth it! A well-tuned PID system can be surprisingly robust.
% Good luck, and don't hesitate to ask for help if you're stuck.

% 1st Note:  In the last lab, you used a PID controller to control the  
% motor speed (using information from the motor encoder).  In this lab, you 
% will be using a PID controller to help the robot follow the line (using 
% information from the IR sensing array).  As a result, you will not be 
% able to just copy and paste your PID code from the last lab to this lab. 

% 2nd Note: When your battery is getting low, the red LEDs on the 
% underside of the reflectance array will turn off and you won't be able 
% to read any reflectance values. If you suspect that your battery is dead, 
% grab an instructor's attention and they will swap your battery for a 
% fully charged one.

% First initialize the reflectance array.
nb.initReflectance();
% Get a reading
vals = nb.reflectanceRead();

% Set the motor offset factor (use the value you found earlier)
mOffScale = 1.7;

% TUNING:
% Start small (ESPECIALLY with the reflectance values, error can range 
% from zero to several thousand!).
% Tip: when tuning kd, it must be the opposite sign of kp to damp
kp = 0.01;
ki = 0;
kd = 0;
% ki = 0.00000001;
% kd = 0.00000001;

% Basic initialization
vals = 0;
prevError = 0;
prevTime = 0;
integral = 0;
derivative = 0;

% Determine a threshold to detect when white is detected 
% (will be used as a threshold for all sensors to know if the robot has 
% lost the line)
whiteThresh = 200; % Max value detected for all white

% The base duty cycle "speed" you wish to travel down the line with
% (recommended values are 9 or 10)
motorBaseSpeed = 10;

tic
% It can be helpful to initialize your motors to a fixed higher duty cycle
% for a very brief moment, just to overcome the gearbox force of static
% friction so that lower duty cycles don't stall out at the start.
% (recommendation: 10, with mOffScale if needed)
nb.setMotor(1, 10);
nb.setMotor(2, 10);
pause(0.03);
while (toc < 5)  % Adjust me if you want to stop your line following 
                 % earlier, or let it run longer.

    % TIME STEP
    dt = toc - prevTime;
    prevTime = toc;

    vals = nb.reflectanceRead();
    % change from a struct to a list fo convenience
    vals = [vals.one, vals.two, vals.three, vals.four];

    calibratedVals = zeros(4);
    % Calibrate sensor readings
    for i = 1:4
        calibratedVals(i) = (vals(i) - minVals(i))/(maxVals(i) - minVals(i));
        % overwrite the calculated calibrated values if get a reading 
        % below or above minVals or maxVals, respectively
        if vals(i) < minVals(i)
            calibratedVals(i) = 0;
        end
        if vals(i) > maxVals(i)
            calibratedVals(i) = maxVals(i);
        end
    end

    % Designing your error term can sometimes be just as important as the
    % tuning of the feedback loop. In this case, how you define your error
    % term will control how sharp the feedback response is depending on
    % where the line is detected. This is similar to the error term we used
    % in the Sensors Line Detection Milestone. (Use the calibrated values 
    % to determine the error.)
    error = calibratedVals(1)*(-3) + calibratedVals(2)*(-1)+ calibratedVals(3) + calibratedVals(4)*3;

    % Calculate I and D terms
    integral = integral + error * dt;

    derivative = (error - prevError)/dt;

    % Set PID
    control = (kp * error + ki * integral + kd * derivative)/100;

    % STATE CHECKING - stops robot if all sensors read white (lost tracking):
    if (vals(1) < whiteThresh && ...
            vals(2) < whiteThresh && ...
            vals(3) < whiteThresh && ...
            vals(4) < whiteThresh)
        % Stop the motors and exit the while loop
        nb.setMotor(1, 0);
        nb.setMotor(2, 0);
        break;
    else
        % LINE DETECTED:
        
        % Remember, we want to travel around a fixed speed down the line,
        % and the control should make minor adjustments that allow the
        % robot to stay centered on the line as it moves.
        m1Duty = (motorBaseSpeed - control);
        m2Duty = (motorBaseSpeed + control);
       
        % Remember from a previous lab  encoders to derive control, you
        % may want to make sure the duty cycles of the motors don't exceed
        % the maximum speed so that your counts stay accurate.

        nb.setMotor(1, m1Duty);
        nb.setMotor(2, m2Duty);
    end

    prevError = error;
end
nb.setMotor(1, 0);
nb.setMotor(2, 0);

%**************************************************************************
%**************************************************************************

%% Main Code Section
% Currently used for testing functions & helper functions
% Before running this main section, please initialize everything on the very
% top section

%% Test helper functions

lineFollowing(nb, minVals, maxVals);


% turnTillLine();
% attemptCenter();
% turnOffLine();




% kickMotors(nb);
% approachWall(nb);

% % while test area
% while true
%     front = nb.ultrasonicRead2();
%     fprintf('Current front value is:%.2f\n', front);
% end

% isitDark = allDark(nb);
% nb.setMotor(1, 20);
% nb.setMotor(2, 20);
% setMotorsToZero(nb);
%% WALL FOLLOWING - TEST
% Use this section to record the reading at different distances
while(true)
    %Take a single ultrasonic reading
    front = nb.ultrasonicRead1();
    left = nb.ultrasonicRead2();
    fprintf('Front dist = %0.0f   Left dist = %0.0f\n', front, left);
    pause(0.5); % adjust me if you want faster or slower samples
end

%% EMERGENCY MOTOR SHUT OFF
% If this section doesn't turn off the motors, turn off the power switch 
% on your motor carrier board.

% Clear motors
nb.setMotor(1, 0);
nb.setMotor(2, 0);

%% X. DISCONNECT
%  Clears the workspace and command window, then
%  disconnects from the nanobot, freeing up the serial port.

clc
delete(nb);
clear('nb');
clear all



%% Main Functions

% Think of using switch cases for below, 

% 1. PID Loops
% Setup gain variables
% Initialize integral, previous error, and previous time terms
% Initialize or perform calculations for targets/values your loop will be working with
% tic
% small delay to prevent toc from blowing up derivative term on first loop
% begin while
	% calculate dt based on toc and previous time
	% update previous time
	% take reading of data
	% Perform conditional checking whether we want to exit the loop (e.g. read all black on reflectance array during line following)
		% exit the loop if so, and perform any needed end behaviors (e.g. setting motors to zero)
	% calculate error term
	% use error to calculate/update integral and derivative terms
	% calculate control signal based on error, integral, and derivative
	% update previous error
	% calculate desired setpoint quantities from control signal
	% apply limits to setpoints if needed
	% apply setpoint to plant (e.g. setting duty cycle for motors)


% 2. Gesture Classification
% initialize variable to track whether we’ve given valid input
% define list of possible output values, in the order that the network was trained on
% while we haven’t given valid input
	% perform gesture classification as we had done in labs 4 and 5 (outputs index of classified output according to the output value list)
	% let user know what was gesture was classified as, and ask to verify
	% perform gesture classification again
	% check if the first gesture was verified according to the second gesture.
		% if so, set valid input variable such that we exit the loop on the next iteration
		% if not, proceed to the next iteration of the loop


% 3. Line Following
% Define a motor speed compensation factor if needed
% Set up PID loop
	% After reading data from the necessary sensors, you should check important states for the robot (e.g. reading all black, meaning a stop was encountered, or all white, meaning you lost the line) and handle them appropriately.
	% Error should be calculated such that the robot seeks to center the reflectance array on the line
	% The robot should move at a specified speed forward, and use the control signal adjust the speed to each motor to turn and keep itself on the line

% 조금 오른쪽으로 기울어져서 간다. 
function lineFollowing(nb, minVals, maxVals)
    disp("Starting LINE FOLLOWING...");
    nb.initReflectance();
    %threshold = 300;            % Reflectance 'dark' threshold (optional)
                                % Threshold 값 글로벌로 할지 고민
    leftBaseSpeed = 12;        % Base speed for both motors (e.g., 40~60)
    rightBaseSpeed = 10;
    offset = 1;               % Speed offset to adjust for turning
    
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
        error = calibrated(1)*(-3) + calibrated(2)*(-1) + ...
                calibrated(3)*(1) + calibrated(4)*(3);
    
        % Exit condition: if robot lost the line completely (all sensors read high)
        % 만약 벗어나면 어떻게해볼지 고민.
        if all(raw > 800)  % allDark 사용 고려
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

% 4. Wall Following
% (True distance-maintaining)
% Set up PID loop
	% Check for all black condition (made a complete circle)
	% Calculate error as the difference between the distance you intend to follow and the measured ultrasonic distance
	% Use prior values of error and/or motor setpoints/encoder rates to determine if the robot is reading a point in front of or behind it, and correct the control signal/motor setpoints accordingly to stabilize.

% OR

% WALL FOLLOWING - FUNCTION
function wallFollowing(nb)
    disp("Starting WALL FOLLOWING...");
    scaleFactor = 0.01615;
    targetDist = 10;    % cm / 값 줄여도 될 듯
    kP = 3;             % need to change
    baseSpeed = 50;     % base motor speed
    turnCounts = 100;   % 90 degree turning encoder count ( need to change)

    % Step 1: Advance until wall
    while true
        front = nb.ultrasonicRead1() * scaleFactor;
        if front < 15
            nb.setMotor(1, 0); nb.setMotor(2, 0);
            break;
        else
            nb.setMotor(1, baseSpeed); nb.setMotor(2, baseSpeed);
        end
        pause(0.05);
    end

    % Step 2: Turn right
    nb.encoderRead(1); nb.encoderRead(2); pause(0.1);
    enc1 = 0; enc2 = 0;
    nb.setMotor(1, 50); nb.setMotor(2, -50);
    while abs(enc1) < turnCounts || abs(enc2) < turnCounts
        val1 = nb.encoderRead(1);
        val2 = nb.encoderRead(2);
        enc1 = enc1 + val1.counts;
        enc2 = enc2 + val2.counts;
        pause(0.01);
    end
    nb.setMotor(1, 0); nb.setMotor(2, 0); pause(0.3);

    % Step 3: Follow wall
    while true
        reflect = nb.reflectanceRead();
        sensors = [reflect.one, reflect.two, reflect.three, reflect.four, reflect.five, reflect.six];
        if all(sensors > 800)
            break;
        end

        left = nb.ultrasonicRead2() * scaleFactor;
        error = targetDist - left;
        correction = kP * error;

        leftSpeed = baseSpeed - correction;
        rightSpeed = baseSpeed + correction;
        leftSpeed = max(min(leftSpeed, 100), -100);
        rightSpeed = max(min(rightSpeed, 100), -100);

        nb.setMotor(1, round(leftSpeed));
        nb.setMotor(2, round(rightSpeed));
        pause(0.05);
    end
    nb.setMotor(1, 0); nb.setMotor(2, 0);
end

% 혹은 이렇게 생각해봐도 될 것 같음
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
		% turn by a specified amount (or turn slowly, reading the ultrasonic until you read a new value greater than or equal to the current exceeded value), then proceed


% 5. Odometry
% (Straight-line)
% Set up PID loop
	% Using measurements of wheel geometry, calculate the needed encoder counts that each motor needs to go
	% Define a default speed for the robot to move at
	% Calculate the error as being the difference between the motor encoder rates (either countspersec or counts divided by a measured dt)
	% Keep track of the total number of encoder counts for one or both motors and exit the loop and stop the motors once you reach the number of encoder counts needed to travel a certain distance.
		% Alternatively, you could just drive and continue until another condition is met (e.g. the RGB sensor reads red)

% (Angular)
% Set up PID loop
	% Using measurements of wheel geometry, calculate the needed encoder counts that each motor needs to go
	% Similarly to the straight line case, we can monitor the encoder counts/rates until we match the needed value, or come within a certain threshold of it.


%% Helper Functions
% Need to fill out these functions
% 한국어 설명: 아래 함수들은 메인 함수들을 위해 도움을 줄 수 있는 간략한 함수들임


% ********* TODO **********
% turn 90 right, turn 90 left helper function 짜보기
% 그 외 필요한거 찾아보기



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
    threshold = 200;    % Adjust threshold as needed
    while true
        vals = nb.reflectanceRead();
        readings = [vals.one, vals.two, vals.three, vals.four];
      
        if any(readings < threshold)
            break;
        end
  
        % Rotate in place by driving wheels in opposite directions
        nb.setMotor(1, 20);  % ex) -50
        nb.setMotor(2, -20);  % ex) 50
    end
    setMotorsToZero(nb);
end


%  attemptCenter(): once a line is detected under the reflectance 
% array, kicks the motors before setting them to zero and looping 
% to slowly center the array on the line.

% 가로줄을 감지 후, 출발하기전에 정비하는 느낌

function attemptCenter(nb)
    threshold = '?';    % Adjust threshold as needed
    
    % allDark 헬퍼 함수 되는지 확인하고 대체
    while true
        vals = nb.reflectanceRead();
        readings = [vals.one, vals.two, vals.three, vals.four];
  
        if any(readings < threshold)
            kickMotors();  % Kick to help settle on line
            break;
        else
            nb.setMotor(1, '?');  % ← rotate to search for line, fill after testing
            nb.setMotor(2, '?');  % ← rotate to search for line, fill after testing
        end
    end
end


%  turnOffLine(): moves the reflectance array off of a line or bar
% by turning in place by a certain amount or for a certain time.

% 가로줄을 감지했을때 센서들이 이미 다 검정색위에 있음
% 이상태를 벗어나기 위한 함수임

function turnOffLine(nb)
    % 벗어나기 위해 앞으로가야함, 모터 속도 설정
    nb.setMotor(1, 10);
    nb.setMotor(2, 10);
    % 몇초동안 갈지 설정, 테스트해봐야함
    pause(0.5);
    % 모터정지, 여기서 reflectance array가 가로줄에서 벗어나야함
    setMotorsToZero(nb);
end


%  kickMotors(): briefly sets the motors to a high duty cycle before 
% returning to modify the duty cycle in a function that calls it. 
% Helps to break the static friction of the gearbox so that the motor 
% can operate at lower duty cycles.

% 이 함수는 모터를 정렬하기 위한 함수임
% 과하면은 튀어나가므로 속도를 굉장히 짧게 가져가야함
function kickMotors(nb)
    nb.setMotor(1, 20);    % ← 테스트 해보고 높은값 넣기
    nb.setMotor(2, 20);  
    pause(0.01);            % 0.03초동안 순간적으로 빠르게 모터 가동
    setMotorsToZero(nb);      % 이후 정지
end


%  approachWall(): drives in a straight line until the front 
% ultrasonic sensor reads below a certain value.
function approachWall(nb)
    targetDistance = 1000;   % Target distance
    scaleFactor = 1;        % Might not need this
  
    while true
        front = nb.ultrasonicRead2() * scaleFactor;
        % Uncomment this if you need to debug
        % fprintf('Current front value is:%.2f\n', front);
        if front < targetDistance
            setMotorsToZero(nb);
            break;  % When wall reached
        else
            nb.setMotor(1, 12);  % ← 접근 속도
            nb.setMotor(2, 10);  
        end
  
        pause(0.05); % Might not need this
    end
end


%  allDark(): checks the reflectance array values to see if all of
% the values are above the threshold needed to classify as “dark.”
% Returns true/false.

% 0이면 검정색 위, 1이면 흰색 위
% 이게 되는지 확인하고, 위에 helper function 이걸로 대체하기

%지금 일부만 올라가도 검정색 가로줄 위에 가있다고 인식됨
function result = allDark(nb)
    nb.initReflectance();
    read = nb.reflectanceRead();
    readings = [read.one, read.two, read.three, read.four];
    result = all(readings < 300);
end


%  setMotorsToZero(): sets the motors on the robot to 0% duty cycle
function setMotorsToZero(nb)
    nb.setMotor(1, 0);
    nb.setMotor(2, 0);
end