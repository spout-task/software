# SPOUT2, two-spout software

- `teensy_firmware/teensy2spout/teensy2spout.ino`, two-spout state-machine firmware.
- `matlab_GUI/SPOUT2.mlapp`, MATLAB App Designer GUI (`AppArduinoConnection.m` handles serial).

**Tasks:** uninstructed LL/LR, instructed LL/LR, two-armed bandit (2ABT), delayed-response (DR), Pavlovian conditioning.
Predefined settings: [settings repo, SPOUT2](https://github.com/spout-task/settings/tree/main/SPOUT2).

## GUI settings in `SPOUT2.mlapp`

This section explains every field, switch, dropdown and button of the SPOUT2 GUI (see the screenshot in the
[software README](https://github.com/spout-task/software)). The column Settings file gives the name of the
parameter in a settings CSV file.

How the GUI works:

* The Teensy runs the task. The GUI sends each value to the Teensy as soon as you change it, and shows what the Teensy reports.
* Fields that do not apply to the selected task are greyed out.
* Times are in milliseconds unless the label says otherwise.
* Fields with Min, Max and Step size: for every trial (or block) the Teensy draws one value at random from Min, Min plus Step size, and so on up to Max. Set Min and Max to the same value for a fixed value.
* The Teensy stores all settings in its EEPROM when you close the GUI with the window close button, and sends them back when the GUI starts. Close the GUI this way to keep your settings.

### Running a session

1. Upload `teensy2spout.ino` to the Teensy, close the Arduino serial monitor, and start `SPOUT2.mlapp`. The GUI finds the Teensy, checks that it runs the SPOUT2 firmware, and loads the settings stored on the Teensy.
2. Press `Load settings` and pick a settings file. The GUI accepts a file whose name ends in `Settings.csv` and whose last row is `MATLAB Code,SPOUT2`, as in the settings file the GUI saves with every session. All values are sent to the Teensy.
3. Type the `Subject name`. Loading settings clears the name, so type it after loading.
4. Press `Start experiment`.
5. The session ends automatically (see Automatically end session) or with one of the buttons under Manually end session.
6. The data are saved in `Documents\Behavior_Data\<date>_<subject name>` on the computer, with `_run2`, `_run3` and so on added if the folder exists. The folder holds `_Events.csv`, `_Settings.csv`, `_Blocks.csv`, `_SyncPulses.csv` and `_ExtSyncPulses.csv`.

### Tasks

Exactly one of the four task switches at the top of Experimental parameters is on. Switching one on switches the others off.
In every task the block decides which spout is correct: the left spout in a left block, the right spout in a right block.

| Switch | Settings file | What the animal does |
|---|---|---|
| `LL/LR` | `taskLLLR` | After the cue, lick the spout of the current block within `Selection duration`. The first lick on either spout is the choice. |
| `2ABT` | `task2ABT` | Two armed bandit. Same choice as LL/LR, but blocks reverse at random (see `Trials per block`). |
| `DR` | `taskDR` | Delayed response. The cue is followed by a delay and a start cue, and only then by the selection window. |
| `Pavlovian` | `taskPavlovian` | No choice. The block cue plays and the block spout gives a reward with `Rewarded trials (%)`. |

Instructed and uninstructed LL/LR use the same task switch. In the instructed version the left and right cues differ (different frequencies, and with `Cues instructed` on also a different speaker). In the uninstructed version both cues have the same frequency and `Cues instructed` is off, so the animal must find the correct spout from the outcomes.

A trial runs through the ITI, the cue, the selection window (not in Pavlovian), the reward delay, the reward or no reward, and the outcome period.
In DR the delay and the start cue come between the cue and the selection window. The state machine figure is in the [software README](https://github.com/spout-task/software).
No lick in the selection window counts as an omission.

### Experimental parameters

| GUI field | Settings file | Unit | What it does | Tasks |
|---|---|---|---|---|
| `Trials per block` Min, Max | `MinBlock`, `MaxBlock` | trials | Sets Min and Max of left and right blocks at once. | All |
| `Left blocks` Min, Max | `MinBlockLeft`, `MaxBlockLeft` | trials | LL/LR, DR and Pavlovian: length of each left block, drawn at random between Min and Max for every new block. Blocks alternate left, right, left. 2ABT: a left block cannot reverse before Min trials; after Min trials it reverses with a 2 percent chance per trial, and after Max trials it always reverses. With Max at 0 the 2 percent chance applies from the first trial and there is no forced reversal. | All |
| `Right blocks` Min, Max | `MinBlockRight`, `MaxBlockRight` | trials | Same for right blocks. | All |
| `Trial start` | `SpoutStart` | Random, Left, Right | Side of the first block of the session. | All |
| `Block switch after correct` | `BlockSwitchAfterCorrectTrials` | off, on | Off: a block ends after its drawn number of trials. On: a block ends after its drawn number of correct trials, so incorrect trials and omissions make the block longer. | LL/LR, DR |
| `ITI duration (ms)` Min, Max, Step size | `MinITI(ms)`, `MaxITI(ms)`, `ITIStep` | ms | Inter trial interval, drawn for every trial. Step size must be larger than 0. | All |
| `ITI enforced non-lick` | `ITIisENL` | off, on | Off: licks during the ITI are only recorded. On: a lick on either spout during the ITI starts an ENL penalty; after the penalty, and once the lick has ended, the ITI starts again from the beginning. | All |
| `ENL penalty (ms)` | `ENLPenaltyDuration` | ms | Duration of the ENL penalty. Active only when `ITI enforced non-lick` is on. | All |
| `Cue duration (ms)` | `CueTime(ms)` | ms | Duration of the left or right cue tone. | All |
| `Cue penalty (ms)` | `CuePenalty(ms)` | ms | 0: licks during the cue are allowed. Larger than 0: a lick during the cue stops the cue, waits this long (and until the lick has ended), and restarts the trial from the ITI. | All |
| `Delay duration (ms)` | `DelayDuration(ms)` | ms | Silent delay between the end of the cue and the start cue. | DR |
| `Delay penalty (ms)` | `DelayPenalty(ms)` | ms | 0: licks during the delay are only recorded. Larger than 0: a lick during the delay waits this long and restarts the trial from the ITI. | DR |
| `Start cue duration (ms)` | `StartCueDuration(ms)` | ms | Duration of the start cue that opens the selection window. | DR |
| `Start cue penalty (ms)` | `StartCuePenalty(ms)` | ms | 0: licks during the start cue are only recorded. Larger than 0: a lick during the start cue stops it, waits this long and restarts the trial from the ITI. | DR |
| `Selection duration (ms)` | `SelectionTime(ms)` | ms | Response window after the cue (in DR, after the start cue). The first lick decides the trial. | LL/LR, 2ABT, DR |
| `Fails until reward` | `FailsUntilReward` | trials | After this many failed trials in a row (incorrect or omission) the correct spout gives a free reward before the next trial. 0 switches it off. | LL/LR, 2ABT, DR |
| `Reward outcome (ms)` | `CorrectTime(ms)` | ms | Outcome period after a correct trial, rewarded or not, and after every Pavlovian trial. It starts when the valve closes. | All |
| `No-rew outcome (ms)` | `IncorrectTime(ms)` | ms | Outcome period after an incorrect trial or an omission. | LL/LR, 2ABT, DR |
| `Reward delay (ms)` | `RewardDelay(ms)` | ms | Wait between the choice lick (in Pavlovian, the end of the cue) and the opening of the valve. | All |
| `Rewarded trials (%)` | `RewardProbability` | percent | Chance that a correct choice is rewarded. An incorrect choice is rewarded with the remaining chance (100 minus this value), so at 100 incorrect choices are never rewarded. Drawn at the start of each trial. | All |
| `Left reward size` Min, Max, Step size | `MinLeft(ms)`, `MaxLeft(ms)`, `LeftStep` | ms | How long the left valve opens, drawn for every trial. Use Calibration to convert it to a water volume. | All |
| `Right reward size` Min, Max, Step size | `MinRight(ms)`, `MaxRight(ms)`, `RightStep` | ms | Same for the right valve. | All |
| `Error light duration (ms)` | `DurationErrorLight` | ms | The error light (`ErrorLightPin`, pin 13) turns on for this long after a lick on the wrong spout. Not after an omission. 0 switches it off. | LL/LR, 2ABT, DR |
| `Lick after reward` | `PavlovianLickToStart` | off, on | On: after a delivered reward, the next trial starts only once the animal has licked the rewarded spout. The Event field shows `Waiting for correct lick` while the Teensy waits. | Pavlovian |

### Execute experiment

| GUI field | Settings file | What it does |
|---|---|---|
| `Event`, `Block`, `Run Time` | | Current task state, current block side, and time since start in seconds. |
| `Load settings` | | Loads a settings file into the GUI and sends all values to the Teensy. |
| `Start experiment` | | Starts the session. |
| `Delay start session (sec)` | `TaskStartDelay` | Seconds between `Start experiment` and the first trial. Sync pulses already run during this time, for example to record a baseline. |
| `Subject name` | `AnimalName` | Used for the data folder and file names. Without a name, the files are saved as `noName`. |
| `Rewards` | `MaxRewards` | Ends the session after this many rewards. |
| `Trials` | `MaxTrials` | Ends the session after this many trials. |
| `Time (min)` | `Timeout(min)` | Ends the session after this many minutes. |
| `Omissions` | `MaxOmissions` | Ends the session after this many omissions in a row. |
| `End of trial` | | Ends the session when the current trial is over. |
| `End of block` | | Ends the session when the current block is over. |
| `Immediate stop` | | Ends the session at once. The files are saved with `Bad` in the name, because the summary of the last block is missing. |
| `Re-save data` | | Saves the session again in a new folder, for example after you add a missing subject name. |

For the four automatic limits, 0 switches the limit off. When a limit is reached, the session ends at the start of the next trial.
The settings file of the session records what ended it in the row `Stopped by`.

### Manual triggering

| GUI field | Settings file | What it does |
|---|---|---|
| `Licks`, `Manual rewards`, `Reset` | | Lick and manual reward counters for each spout. `Reset` sets them to 0. Licks are counted also when no session runs, which is useful to test the lick detectors. |
| `Cue frequency (hz)` left and right | `LeftCueFreq(hz)`, `RightCueFreq(hz)` | Tone frequency of the left and the right cue. Use the same value for both in uninstructed tasks. |
| `Cue` buttons | | Play the left or the right cue for `Cue duration`. |
| `Cues instructed` | `CuesInstructed` | Off: the cue of the current block plays on both speakers. On: the left cue plays only on the left speaker (pin 2) and the right cue only on the right speaker (pin 15). |
| `Reward` buttons | | Open the left or the right valve once, for the current reward size of that side. |
| `Trigger cue and manual reward` | | On: a `Reward` button also plays the cue of that side. Not saved in the settings. |
| `Solenoid duration (ms)` left and right | | Valve opening time for calibration of that side. Changing it also sets `Left reward size` or `Right reward size` Min and Max to this value, so set the reward size again (or load the settings again) after calibrating. |
| `Calibrate` left and right | | Opens that valve 100 times for `Solenoid duration`, with equal closed time in between. Press again to stop. Weigh the water and divide by 100 to get the volume per reward. |
| `Start cue Freq (hz)` | `StartCueFreq(hz)` | Tone frequency of the DR start cue, played on its own speaker pin (`StartCueSpeakerPin`, pin 23). |
| `Start cue` | | Plays the start cue for `Start cue duration`. DR only. |

### Session information and Trial performance

`Trial in block`, `Reward in block` (rewards so far, and the drawn block length), `Num trials`, `Num blocks`, `Num rewards` and `Free rewards` count the session so far.
`Left t2r` and `Right t2r` give the average number of trials until the first reward in left and in right blocks, a simple measure of how fast the animal follows a block switch.
`Reward prob` shows 100 when the current trial will be rewarded if correct, and 0 when not. `Reward size` shows the valve time of the current trial.
The Trial performance plot shows one column per trial: left and right choices with their licks and outcome, and rows for optogenetic stimulation (`Opto`), ENL penalties (`ENL p`), cue penalties (`Cue p`) and free rewards (`Free r`).

### Optogenetics parameters

All fields are greyed out until `Optogenetic stimulation` is on.

| GUI field | Settings file | Unit | What it does |
|---|---|---|---|
| `Optogenetic stimulation` | `Opto` | off, on | Main switch. Switching it off also clears all boxes under Stimulation during. |
| `Block switch` | `OptoDuringBlockSwitch` | box | Stimulate at the start of the ITI of the first trial of each new block. |
| `ITI` | `OptoDuringITI` | box | Stimulate at the start of the ITI. Not on the first trial of the session. With `Correct trials before stimulation` above 0, the previous trial must also be correct. |
| `Cue` | `OptoDuringCue` | box | Stimulate at cue onset. The stimulation stops early at a cue penalty lick or when the outcome starts. |
| `Delay` | `OptoDuringDelay` | box | Stimulate at the start of the delay. DR only. |
| `Start Cue` | `OptoDuringStartCue` | box | Stimulate at the start of the start cue. DR only. |
| `Outcome` | `OptoDuringOutcome` | box | Stimulate at the start of the outcome period after a correct trial, an incorrect trial or an omission. |
| `Reward` | `OptoDuringConsumption` | box | Stimulate when the valve opens on a rewarded correct trial. |
| `Error` | `OptoDuringError` | box | Stimulate at the start of the outcome period after a lick on the wrong spout. Not after an omission. |
| `Trials with stimulation (%)` | `OptoProbability` | percent | Chance that a stimulation opportunity is used. |
| `Correct trials before stimulation` | `CorrectTrialsBeforeOpto` | trials | Number of correct trials in the current block before stimulation can start. 0 allows stimulation from the first trial. Does not apply to `Block switch`. |
| `Stimulation delay (ms)` | `OptoDelay(ms)` | ms | Time from the trigger event to light on. |
| `In block` | `AllowMultiStimBlock` | box | Off: at most one stimulation per block. On: stimulation is possible on every trial. |
| `ENL penalty` | `AllowMultiStimITI` | box | With `ITI`: stimulate again each time the ITI restarts after an ENL penalty. |
| `Cue penalty` | `AllowMultiStimCue` | box | With `Cue`: stimulate again each time the cue restarts after a cue penalty. |
| `Delay penalty` | `AllowMultiStimDelay` | box | With `Delay`: stimulate again each time the delay restarts after a delay penalty. DR only. |
| `Start cue penalty` | `AllowMultiStimStartCue` | box | With `Start Cue`: stimulate again each time the start cue restarts after a start cue penalty. DR only. |
| `Continuous stimulation` | `ContinuousOpto` | box | On: the light stays on for the whole `Stimulation duration`. Off: pulses set by `Pulse duration` and `Stimulation frequency`. |
| `Stimulation duration (ms)` | `OptoDuration(ms)` | ms | Total duration of one stimulation. |
| `Pulse duration (ms)` | `PulseDuration(ms)` | ms | Duration of one light pulse. Must be shorter than 1000 divided by the frequency. |
| `Stimulation frequency (Hz)` | `OptoFrequency(Hz)` | Hz | Pulse rate. |
| `Test stimulation` | | off, on | Turns the light on until switched off, to test the laser or LED. Not saved in the settings. |
| `Power modulation (%)` | `OptoModulation` | percent | Level of the analog output on `OptoModPin` (pin 9), in percent of full scale, read by the [optogenetics power modulator](https://github.com/spout-task/hardware/tree/main/optogenetics_power_modulator). |
| `Constant modulation` | `OptoModContinuous` | off, on | Off: the power level is output only during stimulation, for example for an LED driver. On: the power level is output all the time while optogenetics is on, for example for an AOM that must stay warm; the light itself is switched by `OptoPin`. |
| `Taper stimulation off (ms)` | `OptoTaperOff(ms)` | ms | The last part of each stimulation in which the power ramps down linearly to zero. Works with `Constant modulation` on. |
| `Add distraction light` | `AddRandomOptoLight` | box | Flashes a light on `RandomLightPin` (pin 21) during the whole session, 500 ms on and 0.1 to 1 s off at random, to mask the stimulation light. |

A trial gets at most one stimulation. With several boxes checked under Stimulation during, the first chance in the trial is used.
In the Pavlovian task only `Block switch`, `ITI` and `Cue` can trigger stimulation.

## Pins and options in `teensy2spout.ino`

All pins are set at the top of the sketch. To change a pin, edit its number and upload the sketch again.
The board connectors are explained in the
[Teensy breakout board README](https://github.com/spout-task/hardware/tree/main/teensy_breakout_board).

| Pin | Variable | Function | Default use in SPOUT2 |
|---|---|---|---|
| 2 | `SpeakerPinL` | Left speaker | Used |
| 15 | `SpeakerPinR` | Right speaker | Used |
| 23 | `StartCueSpeakerPin` | Dedicated start (go) cue speaker | Tasks with a start cue, such as delayed response |
| 3 | `SyncPin` | Pseudo random sync pulses for alignment with other systems | Used |
| 22 | `ExtSyncPin` | External sync input (3.3 V maximum), timestamped by the Teensy | Optional |
| 14 | `LeftLickPin` | Left lick input from the lick detector | Used |
| 41 | `RightLickPin` | Right lick input from the lick detector | Used |
| 5 | `LeftRewardPin` | Left solenoid (SLN1) | Used |
| 4 | `RightRewardPin` | Right solenoid (SLN2) | Used |
| 17 | `LeftCueIndicatorPin` | TTL copy of the left tone | Optional |
| 18 | `RightCueIndicatorPin` | TTL copy of the right tone | Optional |
| 16 | `StartCueIndicatorPin` | TTL copy of the start cue | Tasks with a start cue |
| 6 | `SpeakerTTLPin` | TTL copy of both speakers | Optional |
| 19 | `LeftRewardIndicatorPin` | TTL copy of the left solenoid | Optional |
| 20 | `RightRewardIndicatorPin` | TTL copy of the right solenoid | Optional |
| 8 | `ITIIndicatorPin` | TTL during the inter trial interval | Optional |
| 24 | `DelayIndicatorPin` | TTL during the delay period | Delayed response task |
| 10 | `StartStopIndicatorPin` | Short pulse at session start and stop | Optional |
| 40 | `OptoPin` | Optogenetics TTL (light on or off) | Used with optogenetics |
| 1 | `OptoTTLPin` | Copy of the optogenetics TTL (reporter LED) | Optional |
| 9 | `OptoModPin` | PWM for the [optogenetics power modulator](https://github.com/spout-task/hardware/tree/main/optogenetics_power_modulator) | Used with power modulation |
| 21 | `RandomLightPin` | Random background light | Optional |
| 7 | `TrialStartPin` | TTL at trial start | Optional |
| 11 | `CameraTriggerPin` | Camera trigger (2 ms pulses at 50 Hz) | Optional |
| 13 | `ErrorLightPin` | Error light after a wrong lick | Optional |
| 12 | `ExtSyncReportPin` | Mirrors the external sync input on an LED | Optional |
| 39 | `StartStopButtonPin` | Hardware start and stop button | Only if `buttonsAreWiredUp` is `true` |
| 38 | `LeftRewardButtonPin` | Manual left reward button | Only if `buttonsAreWiredUp` is `true` |
| 37 | `RightRewardButtonPin` | Manual right reward button | Only if `buttonsAreWiredUp` is `true` |

Other options at the top of the sketch:

* `SpoutNotButton`: `true` for spouts with the lick detector (a lick is a LOW input), `false` to test with push buttons (a press is a HIGH input). Keep `true` for experiments.
* `buttonsAreWiredUp`: set to `true` only if hardware buttons are connected to pins 37, 38 and 39.
