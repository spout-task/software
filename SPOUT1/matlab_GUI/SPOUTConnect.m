%% SPOUTConnect

% Class, similar to Ofer's ArduinoConnect, that creates an object of the
% serialport class, which calls a configureCallback function to handle
% incoming messages from a Teensy, Arduino, or other USB device. Better
% suited for DualLickGUI because of it's dynamic message handler and
% updated serialport class
%
% Port selection (Dec 2026)
% All free USB serial boards are listed. One board connects directly,
% more than one opens a list dialog. The chosen board is remembered per
% GUI (SPOUT1, SPOUT2) with setpref and preselected next time.
% Windows reads USB vendor IDs through PowerShell, Mac and Linux use the
% port names. Base MATLAB only, no toolboxes.

classdef SPOUTConnect < handle

    properties
        serialConnection        % Serial connection object
        messageCallbackFcn      % Callback function for receiving data
        arduinoMessageString    % Buffer for storing incoming data
    end

    properties (Constant)
        % USB vendor IDs, check against the console list on the rig
        knownVids = {'16C0', 'Teensy'; ...                  % PJRC Teensy
                     '2341', 'Arduino'; ...                 % Arduino LLC
                     '2A03', 'Arduino'; ...                 % Arduino SRL (arduino.org)
                     '1A86', 'Arduino clone (CH340)'; ...   % CH340 USB chip on clones
                     '10C4', 'Arduino clone (CP210x)'};     % CP210x USB chip on clones
        knownNames = {'Arduino', 'Teensy', 'USB Serial Device'}; % old name matching, kept as fallback
        unixPatterns = {'tty.usbmodem', 'tty.usbserial', 'ttyACM', 'ttyUSB'}; % Mac and Linux board ports
        prefGroup = 'SPOUTConnect'; % setpref group that stores the last board per GUI
    end

    methods
        % Constructor for setting up the Arduino connection
        function obj = SPOUTConnect(app, messageHandler, baudRate)

            % notify user
            disp('Scanning USB ports to find Teensy/Arduino/USB Serial Device...') % console note

            obj.messageCallbackFcn = messageHandler;  % Set the initial callback function
            obj.arduinoMessageString = '';            % empty message buffer
            arduinoPortName = obj.selectPort(class(app)); % pick port, ask user if more than one

            if isempty(arduinoPortName)               % no board or user cancelled
                disp('Cannot find open serial port'); % console note
                return;                               % app shows not connected
            end

            % Configure serial connection
            serialPort = serialport(arduinoPortName, baudRate); % Create a serialport object
            configureTerminator(serialPort, "LF"); % Set terminator to '\n'
            configureCallback(serialPort, "terminator", @(port, event) app.defaultHandler(port, event)); % Configure callback for incoming data
            % configureCallback(serialPort, "terminator", @(port, event) obj.messageCallbackFcn(port, event));

            obj.serialConnection = serialPort;  % Store the serial connection
        end

        % Method to change the message handler
        function setMessageHandler(obj, newHandler)
            % Update the message callback function dynamically
            obj.messageCallbackFcn = newHandler;
            configureCallback(obj.serialConnection, "terminator", @(port, event) obj.messageCallbackFcn(port, event));
        end

        % Method to send a message
        function writeString(obj, message)
            % Send a message to the Teensy
            writeline(obj.serialConnection, message);
        end

    end

    methods (Static)
        % Method to pick the port: direct if one board, list dialog if more
        function port = selectPort(appName)
            % SELECTPORT  Return the COM port of the board to use, [] if none or cancelled.
            %   port = SPOUTConnect.selectPort('SPOUT2')

            port = [];                                        % default, nothing found
            prefName = matlab.lang.makeValidName(appName);    % pref name must be a valid variable name
            devs = SPOUTConnect.listDevices();        % all free boards

            if isempty(devs)                                  % no board at all
                return                                        % constructor handles the error
            end

            % console table of what was found
            fprintf('Found %d free board(s):\n', numel(devs)); % header line
            for i = 1:numel(devs)                             % one line per board
                fprintf('  %s\n', devs(i).label);             % port, type, name, serial
            end

            if numel(devs) == 1                               % only one board
                idx = 1;                                      % use it without asking
            else
                % preselect the board used last time by this GUI
                lastId = '';                                  % default, no memory yet
                if ispref(SPOUTConnect.prefGroup, prefName) % stored before?
                    lastId = getpref(SPOUTConnect.prefGroup, prefName); % last board id
                end
                idx0 = find(strcmp({devs.id}, lastId), 1);    % position of last board in list
                if isempty(idx0)                              % last board not connected now
                    idx0 = 1;                                 % preselect first row
                end

                % simple modal list dialog
                [idx, ok] = listdlg( ...
                    'ListString', {devs.label}, ...           % one row per board
                    'SelectionMode', 'single', ...            % pick exactly one
                    'InitialValue', idx0, ...                 % last used board highlighted
                    'Name', [appName ' board selection'], ... % window title
                    'PromptString', 'More than one board found. Select the board to use:', ... % instruction
                    'OKString', 'Connect', ...                % button text
                    'ListSize', [500 150]);                   % wide enough for long names
                if ~ok                                        % user pressed cancel
                    disp('No board selected');                % console note
                    return                                    % constructor handles the error
                end
            end

            setpref(SPOUTConnect.prefGroup, prefName, devs(idx).id); % remember for next time
            port = devs(idx).port;                            % port to open
            disp(['Connected with ' devs(idx).type ' on ' port]); % console note, same style as before
        end

        % Method to list all free Arduino/Teensy boards
        function devs = listDevices()
            % LISTDEVICES  Struct array (port, type, name, id, label) of free boards.
            %   devs = SPOUTConnect.listDevices()

            devs = SPOUTConnect.makeDev({}, {}, {}, {}); % empty struct array, fixed fields
            freePorts = cellstr(serialportlist("available"));    % ports not opened by another program

            if ispc
                % Windows: ask PowerShell for every present device with a COM port
                cmd = ['powershell -NoProfile -Command "Get-CimInstance Win32_PnPEntity | ' ... % all plug and play devices
                       'Where-Object { $_.Name -match ''\(COM\d+\)'' } | ' ...                % only those with a COM port
                       'ForEach-Object { $_.Name + ''|'' + $_.PNPDeviceID }"'];               % name|device id per line
                [status, out] = system(cmd);                       % run it, no toolbox needed

                if status ~= 0                                     % PowerShell failed
                    warning('SPOUTConnect:noDeviceInfo', ...
                        'Could not read USB device info, listing all free ports without type'); % loud fallback
                    for i = 1:numel(freePorts)                     % every free port
                        devs(end+1) = SPOUTConnect.makeDev(freePorts{i}, 'unknown', [freePorts{i} '  unknown device'], freePorts{i}); %#ok<AGROW> % port only
                    end
                    return                                         % done
                end

                lines = strtrim(splitlines(out));                  % one device per line
                lines = lines(contains(lines, '|'));               % drop empty lines
                for i = 1:numel(lines)                             % loop over devices
                    parts = split(lines{i}, '|');                  % name and device id
                    name = parts{1};                               % e.g. USB Serial Device (COM5)
                    id = parts{2};                                 % e.g. USB\VID_16C0&PID_0483\12345670
                    tok = regexp(name, '\((COM\d+)\)', 'tokens', 'once'); % COM number from name
                    if isempty(tok)                                % no COM port in name
                        continue                                   % not a serial port
                    end
                    port = tok{1};                                 % e.g. COM5
                    cleanName = regexprep(name, '\s*\(COM\d+\)', ''); % name without (COMx)

                    % board type from USB vendor ID, else from the old name matching
                    vid = regexp(id, 'VID_([0-9A-Fa-f]{4})', 'tokens', 'once'); % vendor ID if USB
                    type = '';                                     % default, not a board
                    if ~isempty(vid)                               % USB device
                        row = find(strcmpi(SPOUTConnect.knownVids(:, 1), vid{1}), 1); % known vendor?
                        if ~isempty(row)
                            type = SPOUTConnect.knownVids{row, 2}; % Teensy, Arduino, clone
                        end
                    end
                    if isempty(type) && contains(cleanName, SPOUTConnect.knownNames) % old rule
                        type = 'USB serial device';                % same devices as before still count
                    end
                    if isempty(type)                               % e.g. motherboard COM1, Bluetooth, FTDI lab device
                        fprintf('  ignored: %s %s\n', port, cleanName); % console note
                        continue                                   % not offered
                    end
                    if ~ismember(port, freePorts)                  % opened by Arduino IDE, Bonsai, other GUI
                        fprintf('  busy:    %s %s %s\n', port, type, cleanName); % console note
                        continue                                   % cannot open it anyway
                    end

                    % USB serial number, real ones have no & (Windows made ones do)
                    idParts = split(id, '\');                      % USB, VID_PID, serial
                    sn = idParts{end};                             % last part
                    if contains(sn, '&')                           % generated by Windows, not a real serial
                        snText = '';                               % do not show it
                    else
                        snText = ['   SN ' sn];                    % show serial, separates two Teensies
                    end
                    label = sprintf('%-6s  %-22s  %s%s', port, type, cleanName, snText); % dialog row
                    devs(end+1) = SPOUTConnect.makeDev(port, type, label, id); %#ok<AGROW> % add board
                end

            else
                % Mac and Linux: boards show up as usbmodem, usbserial, ttyACM or ttyUSB
                for i = 1:numel(freePorts)                         % every free port
                    port = freePorts{i};                           % e.g. /dev/tty.usbmodem12345601
                    if contains(port, SPOUTConnect.unixPatterns) % looks like a board
                        devs(end+1) = SPOUTConnect.makeDev(port, 'USB serial device', port, port); %#ok<AGROW> % name holds Teensy serial
                    end
                end
            end
        end

        % Method to build one device entry
        function dev = makeDev(port, type, label, id)
            % MAKEDEV  One device struct with fixed fields (empty cells give an empty array).
            %   dev = SPOUTConnect.makeDev('COM5', 'Teensy', 'COM5  Teensy ...', 'USB\VID_16C0...')

            dev = struct('port', port, 'type', type, 'label', label, 'id', id); % fixed field order
        end
    end
end
