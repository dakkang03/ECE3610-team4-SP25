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
% Section 3 ~ 5 is currently from previous lab for testing the line 
% detection & motor feedback. Please merge the code into the final code 
% format.
% ********************************************************************
%
%
% Lastly modified: 4/1/2025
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
% D3
% D4
% D5
% D6  - Do not use it
% D7
% D8  - Reflectance sensor 2
% D9  - RESERVED BY MOTOR CARRIER
% D10 - Reflectance sensor 3
% D11 - Reflectance sensor 4
% D12 - Reflectance sensor 5
% D13
% D14
%
%%%%%%%%%%%%%


%% CONNECT TO YOUR NANOBOT
%  Remember to replace the first input argument with text corresponding to
%  the correct serial port you found through the Arduino IDE. Note that the
%  clc and clear all will clear your command window and all saved
%  variables!

clc
clear all
nb = nanobot('COM3', 115200, 'serial');


%% INITIALIZING COMPONENTS & GLOBAL VARIABLE DEFINITION
% Section for initializing components for reading analog & digital inputs.
% The order of initializing will be:
% 1. Two ultrasonic sensors
% 2. RGB color detection sesnor
% 3. Calibration with white/black background (6 reflectance values will
% be read)
% (Add more if needed)

% Initizaliztion code comes here
%

% Define global variables here
% 


%% 3.  TEST IF ROBOT GOES STRAIGHT (NO LINE FOLLOWING YET)

% Section 3~5 will be testing line tracking with previous lab code.

mOffScale = 1.15; % Start with 1 so both motors have same duty cycle.

% The base duty cycle "speed" you wish to travel 
% (recommended values are 9 or 10)
motorBaseSpeed = 9;

% Set the duty cycle of each motor
m1Duty = mOffScale * motorBaseSpeed;
m1Duty = motorBaseSpeed;

tic
% It can be helpful to initialize your motors to a fixed higher duty cycle
% for a very brief moment, just to overcome the gearbox force of static
% friction so that lower duty cycles don't stall out at the start.
% (recommendation: ~10, with mOffScale if needed)
nb.setMotor(1, mOffScale * 10);
nb.setMotor(2, 10);
pause(0.03);
tic;
while toc < 3
    nb.setMotor(1, mOffScale * motorBaseSpeed);
    nb.setMotor(2, motorBaseSpeed);
end
nb.setMotor(1, 0);
nb.setMotor(2, 0);


%% 4.  CALIBRATE THE SENSOR VALUES 
% The values provided by the sensor array at the front of the robot will 
% vary depending on lighting conditions even though it uses IR and each
% sensor has its own source.  For example, if the projector is on, it could
% change the performance of your line sensing.  As a result, its a good
% idea to use calibrated sensor values to account for the current 
% conditions.  In the next two sections, we will record the max and min
% values.


%% MIN REFLECTANCE VALUE CALIBRATION (white background)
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


%% MAX REFLECTANCE VALUE CALIBRATION (all sensors over black tape)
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


%% 5.  LINE FOLLOWING PID LOOP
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


%% Below are Pseudocodes and Helper Functions for this project (SHOULD FILL THESE OUT!)
%% Pseudocodes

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

%% 

% 4. Wall Following
% (True distance-maintaining)
% Set up PID loop
	% Check for all black condition (made a complete circle)
	% Calculate error as the difference between the distance you intend to follow and the measured ultrasonic distance
	% Use prior values of error and/or motor setpoints/encoder rates to determine if the robot is reading a point in front of or behind it, and correct the control signal/motor setpoints accordingly to stabilize.

% OR



%% 2. Connecting and initializing the ultrasonic rangefinder
%  First, we need to set up the rangefinding module. Find some code in
%  nanobot_demo.m to help you initialize the ultrasonic rangefinder. Wire
%  up your rangefinder according to Vcc, GND, and the trigger/echo pins you
%  selected for initialization.

% Solution:
%Initialize the ultrasonic sensor with TRIGPIN, ECHOPIN
nb.initUltrasonic1('D3','D4')
nb.initUltrasonic2('D5','D7')
% front = nb.ultrasonicRead1();
left = nb.ultrasonicRead2();
%Take a single ultrasonic reading
fprintf('Front dist = %0.0f\n Left dist = %0.0f\n', front,left);

%% 3. Exploring the rangefinder
% In the sections below, using your ruler, you will find the scale factor, 
% resolution, max and min range, and linearity of your ultrasonic 
% rangefinder. See included diagrams for help with visualizing each of 
% these.

% You will record the data by hand.  In the "Graphing custom data" section, 
% there is an array of values representing distances along your ruler 
% in cm.  Record the ultrasonic reading you get at a spacing of every 
% 2 cm in a separate array.

%% Reading Ultrasonic Data:
% Use this section to record the reading at different distances
while(true)
    %Take a single ultrasonic reading
    front = nb.ultrasonicRead1();
    left = nb.ultrasonicRead2();
    fprintf('Front dist = %0.0f   Left dist = %0.0f\n', front, left);
    pause(0.5); % adjust me if you want faster or slower samples
end

%% Graphing Custom Data:
dist = [2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24, 26, 28, 30]; % in cm
% Replace the strings below with the appropriate value measured at the
% corresponding distance:
val = [210, 393, 537, 718, 787, 860, 867, 878, 916, 1103, 1178, 1230, 1349, 1630, 1659];
% For plotting your data:
fit = polyfit(dist, val, 1);
scatter(dist, val);
hold on
plot(dist, polyval(fit,dist), '-r');   % plot the regression line
hold off

%% Finding Scale Factor
% The scale factor of our ultrasonic rangefinder can be thought of as the
% coefficient that converts between the rangefinder's numeric output, and
% the physical distance that the measurement corresponds to.
% In this case, we can solve for an average scale factor by using the
% measured values we recorded at 2 cm increments
arraySize = size(dist, 2); 
scaleFactorList = zeros(1, arraySize);
for i = 1:arraySize
    scaleFactorList(i) = val(i)/dist(i); % In [units/cm], according to array index
end
avgScaleFactor = mean(scaleFactorList);
fprintf("The average scale factor is %.3f units/cm\n", avgScaleFactor);

%% Finding Sensor Resolution
% To find the resolution of your sensor, find the smallest distance change
% that results in a reading change of your rangefinder.
resolution = min(diff(val));

%% Measuring Linearity
% To get an estimate of the linearity of your sensor, we can use the R^2
% value of a linear regression to get a sense of how well our rangefinder
% correlates with a true linear response.
% Using your scale factor, create an array of expected outputs at each
% value of dist
yCalc = zeros(1, arraySize);
for i = 1:arraySize
    %yCalc(i) = polyval(fit, dist(i)); % y(i) = m * x(i), what do m and x correspond to? 
    yCalc(i) = avgScaleFactor*dist(i);
end
Rsq = 1 - sum((val - yCalc).^2)/sum((val - mean(val)).^2); % Formula for R^2
fprintf("The R^2 value for a pure linear fit based on the scale factor is: %f\n", Rsq);

%% Max and Min Range
% These are the extreme values at which your rangefinder still measures a
% stable value. Due to the crowded classroom with many other active
% rangefinder pulses, measuring a stable max range could prove difficult.
% Experiment and find out what you can get as your minimum and maximum
% effective ranges
minRange = 210;
maxRange = 1736;

%% 4. Varying LED intensity
% Write code to make your LED vary its brightness based on the distance the
% ultrasonic sensor reads.

% Solution:
nb.initUltrasonic('D8', 'D7'); % Fill in with your ultrsonic trigger and echo pins
nb.initRGB('D12','D11','D10'); % Fill in with your RGB module pins
while (true)
    pulseVal = nb.ultrasonicRead();
    cmVal = pulseVal / avgScaleFactor;
    fprintf("Last read: %0.1f cm\n",cmVal);
    relBright = round(((pulseVal - minRange)/(maxRange - minRange))*255); % linear interpolation based on custom data. HINT: see lab3 or lab4's use of it
    if (relBright > 255)
        relBright = 255;
    elseif (relBright < 0)
        relBright = 0;
    end
    nb.setRGB(255-relBright, 0, 0); % So that LED intensity decreases at further distance
    pause(0.05); % Don't gotta go too fast
end
%% 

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

%turnTillLine(): turns in place (center of mass doesn’t move) until the reflectance sensor reads a  line detected condition.

%kickMotors(): briefly sets the motors to a high duty cycle before returning to modify the duty cycle in a function that calls it. Helps to break the static friction of the gearbox so that the motor can operate at lower duty cycles.

%attemptCenter(): once a line is detected under the reflectance array, kicks the motors before setting them to zero and looping to slowly center the array on the line.

%initAllSensors(): an all-in-one function to initialize the needed sensors that you can run once at the start of your program.

%approachWall(): drives in a straight line until the front ultrasonic sensor reads below a certain value.

%setMotorsToZero(): sets the motors on the robot to 0% duty cycle

%allDark(): checks the reflectance array values to see if all of the values are above the threshold needed to classify as “dark.” Returns true/false.

%turnOffLine(): moves the reflectance array off of a line or bar by turning in place by a certain amount or for a certain time.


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
