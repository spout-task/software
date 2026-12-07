# SPOUT1, one-spout software

- `teensy_firmware/teensy1spout/teensy1spout.ino`, one-spout state-machine firmware.
- `matlab_GUI/SPOUT1.mlapp`, MATLAB App Designer GUI (`AppArduinoConnection.m` handles serial).

**Tasks:** go/no-go, stop-signal, fixed-ratio, progressive-ratio, Pavlovian conditioning.
Predefined settings: [settings repo, SPOUT1](https://github.com/spout-task/settings/tree/main/SPOUT1).

## GUI settings in `SPOUT1.mlapp`

This section explains every field, switch, dropdown and button of the SPOUT1 GUI (see the screenshot in the
[software README](https://github.com/spout-task/software)). The column Settings file gives the name of the
parameter in a settings CSV file.

How the GUI works:

* The Teensy runs the task. The GUI sends each value to the Teensy as soon as you change it, and shows what the Teensy reports.
* Fields that do not apply to the selected task are greyed out.
* Times are in milliseconds unless the label says otherwise.
* Fields with Min, Max and Step size: for every trial (or block) the Teensy draws one value at random from Min, Min plus Step size, and so on up to Max. Set Min and Max to the same value for a fixed value.
* The Teensy stores all settings in its EEPROM when you close the GUI with the window close button, and sends them back when the GUI starts. Close the GUI this way to keep your settings.

### Running a session

1. Upload `teensy1spout.ino` to the Teensy, close the Arduino serial monitor, and start `SPOUT1.mlapp`. The GUI finds the Teensy, checks that it runs the SPOUT1 firmware, and loads the settings stored on the Teensy.
2. Press `Load settings` and pick a settings file. The GUI accepts a file whose name ends in `Settings.csv` and whose last row is `MATLAB Code,SPOUT1`, as in the settings file the GUI saves with every session. All values are sent to the Teensy.
3. Type the `Subject name`. Loading settings clears the name, so type it after loading.
4. Press `Start experiment`.
5. The session ends automatically (see Automatically end session) or with one of the buttons under Manually end session.
6. The data are saved in `Documents\Behavior_Data\<date>_<subject name>` on the computer, with `_run2`, `_run3` and so on added if the folder exists. The folder holds `_Events.csv`, `_Settings.csv`, `_Blocks.csv`, `_SyncPulses.csv` and `_ExtSyncPulses.csv`.

### Tasks

Exactly one of the four task switches at the top of Experimental parameters is on. Switching one on switches the others off.
The labels for block A and block B change with the task.

| Switch | Settings file | Block A | Block B |
|---|---|---|---|
| `Go-Nogo` | `taskGoNogo` | Go: lick at least `# Go licks` times within `Selection duration` | Nogo: do not lick for `Nogo duration` after the cue |
| `Stop-signal` | `taskStop` | Reward: lick at least `# Selection licks` times within `Selection duration` | Stop: cue B (the stop cue) plays during the selection window; no new lick after the stop cue until the window ends |
| `Ratio` | `taskRatio` | One trial type: reach the required number of licks within `Selection duration` | Not used, no blocks |
| `Pavlovian` | `taskPavlovianCond` | CS+: cue A, rewarded with `Rewarded trials (%)` | CS minus: cue B, never rewarded |

A trial runs through the ITI, the cue, the selection window (not in Pavlovian), the reward delay, the reward or no reward, and the outcome period.
The state machine figure is in the [software README](https://github.com/spout-task/software).
No lick in the selection window counts as an omission.

### Experimental parameters

| GUI field | Settings file | Unit | What it does | Tasks |
|---|---|---|---|---|
| `Trials per block` Min, Max | `MinBlock`, `MaxBlock` | trials | Sets Min and Max of block A and block B at once. | Go-Nogo, Stop-signal, Pavlovian |
| `Block A` Min, Max (shown as `Block Go`, `Block Reward` or `Block CS+`) | `MinBlockA`, `MaxBlockA` | trials | Length of each block A, drawn at random between Min and Max for every new block. Blocks alternate A, B, A, B. | Go-Nogo, Stop-signal, Pavlovian |
| `Block B` Min, Max (shown as `Block Nogo`, `Block Stop` or `Block CS-`) | `MinBlockB`, `MaxBlockB` | trials | Same for block B. | Go-Nogo, Stop-signal, Pavlovian |
| `Trial start` | `SpoutStart` | Random, A, B | Block type of the first block of the session. | Go-Nogo, Stop-signal, Pavlovian |
| `Block switch after correct` | `BlockSwitchAfterCorrectTrials` | off, on | Off: a block ends after its drawn number of trials. On: a block ends after its drawn number of correct trials, so incorrect trials and omissions make the block longer. | Go-Nogo, Stop-signal |
| `ITI duration (ms)` Min, Max, Step size | `MinITI(ms)`, `MaxITI(ms)`, `ITIStep` | ms | Inter trial interval, drawn for every trial. Step size must be larger than 0. | All |
| `ITI enforced non-lick` | `ITIisENL` | off, on | Off: licks during the ITI are only recorded. On: a lick during the ITI starts an ENL penalty; after the penalty, and once the lick has ended, the ITI starts again from the beginning. | All |
| `ENL penalty (ms)` | `ENLPenaltyDuration` | ms | Duration of the ENL penalty. Active only when `ITI enforced non-lick` is on. | All |
| `Cue duration (ms)` | `CueTime(ms)` | ms | Duration of the cue tone. Also the duration of the stop cue. | All |
| `Cue penalty (ms)` | `CuePenalty(ms)` | ms | 0: licks during the cue are allowed. Larger than 0: a lick during the cue stops the cue, waits this long (and until the lick has ended), and restarts the trial from the ITI. | All |
| `Selection duration (ms)` | `SelectionTime(ms)` | ms | Response window that starts when the cue ends. Go-Nogo Go trials and Ratio: the trial is correct as soon as enough licks are made. Stop-signal: the window always runs to the end and the trial is scored then. Not used for Nogo trials. | Go-Nogo, Stop-signal, Ratio |
| `Fails until reward` | `FailsUntilReward` | trials | After this many failed trials in a row (incorrect or omission) the animal gets a free reward before the next trial. 0 switches it off. | Go-Nogo, Stop-signal, Ratio |
| `Reward outcome (ms)` | `CorrectTime(ms)` | ms | Outcome period after a correct trial, rewarded or not, and after a CS+ trial. It starts when the valve closes. | All |
| `No-rew outcome (ms)` | `IncorrectTime(ms)` | ms | Outcome period after an incorrect trial, an omission, or a CS minus trial. | All |
| `Reward delay (ms)` | `RewardDelay(ms)` | ms | Wait between the correct response (in Pavlovian, the end of the cue) and the opening of the valve. | All |
| `Rewarded trials (%)` | `RewardProbability` | percent | Chance that a correct trial is rewarded. Drawn at the start of each trial. CS minus trials are never rewarded. | All |
| `Reward size` Min, Max, Step size | `MinReward(ms)`, `MaxReward(ms)`, `RewardStep` | ms | How long the valve opens, drawn for every trial. Use Calibration to convert it to a water volume. | All |
| `# Go licks` | `GoNumberLicks` | licks | Go trials: licks needed within `Selection duration`. Fewer licks (but at least one) is an incorrect trial. | Go-Nogo |
| `Nogo duration (ms)` | `NogoHoldDuration` | ms | Nogo trials: time after the cue the animal must not lick. Any lick, including one that started during the cue, makes the trial incorrect. | Go-Nogo |
| `# Selection licks` | `StopNumberLicks` | licks | Stop-signal Reward trials: licks needed within `Selection duration`. | Stop-signal |
| `Free reward trials (%)` | `RandomRewardProb` | percent | Share of trials replaced by an unannounced reward without a cue. 0 switches it off. | Pavlovian |
| `Ratio type` | `RatioFixed` | Progressive, Fixed | Fixed: the same number of licks every trial. Progressive: the number grows every trial. | Ratio |
| `# PR licks` | `PRNumberStartLicks` | licks | Progressive ratio: licks needed on trial 1. The requirement grows by about 22 percent per trial (exponential rate 0.2, Richardson and Roberts 1996), rounded. A start of 5 gives 5, 6, 7, 9, 11, 14, 17, 20 licks. | Ratio |
| `# FR licks` | `FRNumberLicks` | licks | Fixed ratio: licks needed on every trial. | Ratio |
| `Error light duration (ms)` | `DurationErrorLight` | ms | The error light turns on for this long after an incorrect trial, an omission or a failed stop. Not after a correct trial without reward. 0 switches it off. In SPOUT1 the error light pin is off by default; set `ErrorLightPin` in the sketch (see below). | Go-Nogo, Stop-signal, Ratio |
| `SSD staircase` | `SSDStaircase` | off, on | Off: the stop onset is drawn at random for every Stop trial. On: the stop onset starts halfway between Min and Max, gets one Step size shorter after a successful stop and one Step size longer after a failed stop, within Min and Max. | Stop-signal |
| `Stop onset (ms)` Min, Max, Step size | `SSDMin(ms)`, `SSDMax(ms)`, `SSDStep(ms)` | ms | Stop signal delay: time from the start of the selection window to the stop cue. It is capped at `Selection duration` minus `Cue duration`, so the stop cue always plays in full. | Stop-signal |

### Execute experiment

| GUI field | Settings file | What it does |
|---|---|---|
| `Event`, `Block`, `Run Time` | | Current task state, current block type, and time since start in seconds. |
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
| `Licks`, `Manual rewards`, `Reset` | | Lick counter and manual reward counter. `Reset` sets both to 0. Licks are counted also when no session runs, which is useful to test the lick detector. |
| `Cue frequency (hz)` left and right (shown as `Cue Go` and `Cue Nogo`, and so on) | `ACueFreq(hz)`, `BCueFreq(hz)` | Tone frequency of cue A and cue B. |
| `Cue` buttons | | Play cue A or cue B for `Cue duration`. |
| `Cues instructed` | `CuesInstructed` | Off: both cues play on both speaker pins. On: cue A plays only on speaker pin A (pin 2) and cue B only on speaker pin B (pin 15). Keep it off on the default rig with one speaker, otherwise cue B is silent. |
| `Reward` | | Opens the valve once, for the current reward size. |
| `Trigger cue and manual reward` | | On: `Reward` also plays cue A. Not saved in the settings. |
| `Solenoid duration (ms)` | | Valve opening time for calibration. Changing it also sets `Reward size` Min and Max to this value, so set the reward size again (or load the settings again) after calibrating. |
| `Calibrate` | | Opens the valve 100 times for `Solenoid duration`, with equal closed time in between. Press again to stop. Weigh the water and divide by 100 to get the volume per reward. |

### Session information and Trial performance

`Trial in block`, `Reward in block` (rewards so far, and the drawn block length), `Num trials`, `Num blocks`, `Num rewards` and `Free rewards` count the session so far.
`Reward prob` shows 100 when the current trial will be rewarded if correct, and 0 when not. `Reward size` shows the valve time of the current trial.
The Trial performance plot shows one column per trial: block A and block B trials with their licks and outcome, and rows for optogenetic stimulation (`Opto`), ENL penalties (`ENL p`), cue penalties (`Cue p`) and free rewards (`Free r`).

### Optogenetics parameters

All fields are greyed out until `Optogenetic stimulation` is on.

| GUI field | Settings file | Unit | What it does |
|---|---|---|---|
| `Optogenetic stimulation` | `Opto` | off, on | Main switch. Switching it off also clears all boxes under Stimulation during. |
| `Block switch` | `OptoDuringBlockSwitch` | box | Stimulate at the start of the ITI of the first trial of each new block. |
| `ITI` | `OptoDuringITI` | box | Stimulate at the start of the ITI. Not on the first trial of the session. |
| `Cue` | `OptoDuringCue` | box | Stimulate at cue onset. The stimulation stops early at a cue penalty lick or when the outcome starts. |
| `Outcome` | `OptoDuringOutcome` | box | Stimulate at the start of the outcome period of every trial, whatever the outcome. |
| `Reward` | `OptoDuringConsumption` | box | Stimulate when the valve opens on a rewarded correct trial. |
| `Error` | `OptoDuringError` | box | Stimulate at the start of the outcome period after an incorrect trial, an omission or a failed stop. |
| `Trials with stimulation (%)` | `OptoProbability` | percent | Chance that a stimulation opportunity is used. |
| `Correct trials before stimulation` | `CorrectTrialsBeforeOpto` | trials | Number of correct trials in the current block before stimulation can start. 0 allows stimulation from the first trial. Does not apply to `Block switch`. |
| `Stimulation delay (ms)` | `OptoDelay(ms)` | ms | Time from the trigger event to light on. |
| `In block` | `AllowMultiStimBlock` | box | Off: at most one stimulation per block. On: stimulation is possible on every trial. |
| `ENL penalty` | `AllowMultiStimITI` | box | With `ITI`: stimulate again each time the ITI restarts after an ENL penalty. |
| `Cue penalty` | `AllowMultiStimCue` | box | With `Cue`: stimulate again each time the cue restarts after a cue penalty. |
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

## Pins and options in `teensy1spout.ino`

All pins are set at the top of the sketch. To change a pin, edit its number and upload the sketch again.
A pin set to 66 is switched off (the Teensy 4.1 has no pin 66). The board connectors are explained in the
[Teensy breakout board README](https://github.com/spout-task/hardware/tree/main/teensy_breakout_board).

| Pin | Variable | Function | Default use in SPOUT1 |
|---|---|---|---|
| 2 | `SpeakerPinA` | Tone for cue A | Used |
| 15 | `SpeakerPinB` | Tone for cue B (second speaker) | Optional; the default rig plays both cues on one speaker |
| 3 | `SyncPin` | Pseudo random sync pulses for alignment with other systems | Used |
| 22 | `ExtSyncPin` | External sync input (3.3 V maximum), timestamped by the Teensy | Optional |
| 14 | `LickPin` | Lick input from the lick detector | Used |
| 5 | `RewardPin` | Solenoid (SLN1) | Used |
| 41 | `UnusedLickPin` | Kept so the same board works for SPOUT1 and SPOUT2 | Not used |
| 4 | `UnusedRewardPin` | Kept so the same board works for SPOUT1 and SPOUT2 | Not used |
| 17 | `CueAIndicatorPin` | TTL, high during cue A | Optional |
| 18 | `CueBIndicatorPin` | TTL, high during cue B | Optional |
| 6 | `SpeakerTTLPin` | TTL copy of both speakers | Optional |
| 19 | `RewardIndicatorPin` | TTL, high during reward | Optional |
| 20 | `UnusedRewardIndicatorPin` | Kept for SPOUT2 compatibility | Not used |
| 8 | `ITIIndicatorPin` | TTL during the inter trial interval | Optional |
| 10 | `StartStopIndicatorPin` | Pulse at session start and stop | Optional |
| 40 | `OptoPin` | Optogenetics TTL (light on or off) | Used with optogenetics |
| 1 | `OptoTTLPin` | Copy of the optogenetics TTL (reporter LED) | Optional |
| 9 | `OptoModPin` | PWM for the [optogenetics power modulator](https://github.com/spout-task/hardware/tree/main/optogenetics_power_modulator) | Used with power modulation |
| 21 | `RandomLightPin` | Random background light | Optional |
| 7 | `TrialStartPin` | TTL at trial start | Optional |
| 12 | `ExtSyncReportPin` | Mirrors the external sync input on an LED | Optional |
| 66 | `CameraTriggerPin` | Camera trigger (2 ms pulses at 50 Hz) | Off; set a free pin (for example 11, as in SPOUT2) to use it |
| 66 | `ErrorLightPin` | Error light | Off; set a free pin (for example 13) to use it |
| 66 | `StartStopButtonPin`, `RewardButtonPin` | Hardware buttons for start and stop, and manual reward | Off |

Other options at the top of the sketch:

* `SpoutNotButton`: `true` for spouts with the lick detector (a lick is a LOW input), `false` to test with push buttons (a press is a HIGH input). Keep `true` for experiments.
* `buttonsAreWiredUp`: set to `true` only if hardware buttons are connected to the button pins.
