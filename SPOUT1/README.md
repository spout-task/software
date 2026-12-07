# SPOUT1, one-spout software

- `teensy_firmware/teensy1spout/teensy1spout.ino`, one-spout state-machine firmware.
- `matlab_GUI/SPOUT1.mlapp`, MATLAB App Designer GUI (`SPOUTConnect.m` handles serial, `func_set_tooltips_spout1.m` sets the hover help).

**Tasks:** go/no-go, stop-signal, fixed-ratio, progressive-ratio, Pavlovian conditioning.
Predefined settings: [settings repo, SPOUT1](https://github.com/spout-task/settings/tree/main/SPOUT1).

## GUI settings in `SPOUT1.mlapp`

A short explanation of every part of the GUI. The same text appears when you hover over a field in the GUI.
Settings file gives the name of the parameter in a settings CSV file.

* Each value is sent to the Teensy as soon as you change it.
* Fields that do not apply to the selected task are greyed out.
* Times are in milliseconds unless the label says otherwise.
* Min, Max and Step size: every trial (or block) gets a random value from Min to Max in steps of Step size.
* Close the GUI with the window close button to store the settings on the Teensy.

### Running a session

1. Upload `teensy1spout.ino` to the Teensy and start `SPOUT1.mlapp`.
2. Press `Load settings` and choose a settings file.
3. Type the `Subject name`.
4. Press `Start experiment`.
5. The session ends automatically or with one of the end buttons. The data are saved in `Documents\Behavior_Data\<date>_<subject name>`.

### Tasks

One task switch is on at a time.
The labels of block A and block B change with the task, for example `Block Go` and `Block Nogo`.

| GUI field | Settings file | What it does |
|---|---|---|
| `Go-Nogo` | `taskGoNogo` | Go-Nogo task. Go: lick at least # Go licks times. Nogo: do not lick for Nogo duration. |
| `Stop-signal` | `taskStop` | Stop-signal task. Reward: lick at least # Selection licks times. Stop: stop licking after the stop cue. |
| `Ratio` | `taskRatio` | Ratio task. Make the required number of licks within Selection duration. |
| `Pavlovian` | `taskPavlovianCond` | Pavlovian task. CS+ is rewarded with Rewarded trials (%), CS minus is never rewarded. |

### Experimental parameters

| GUI field | Settings file | What it does |
|---|---|---|
| `Trials per block` Min, Max | `MinBlock`, `MaxBlock` | Sets Min and Max of both block types at once. |
| `Block A` Min, Max | `MinBlockA`, `MaxBlockA` | Trials in each A block, drawn between Min and Max. |
| `Block B` Min, Max | `MinBlockB`, `MaxBlockB` | Trials in each B block, drawn between Min and Max. |
| `Trial start` | `SpoutStart` | Block type of the first block of the session. |
| `Block switch after correct` | `BlockSwitchAfterCorrectTrials` | Off: a block ends after its number of trials. On: only correct trials count toward the block length. |
| `ITI duration (ms)` Min, Max, Step size | `MinITI(ms)`, `MaxITI(ms)`, `ITIStep` | Time between trials, drawn between Min and Max in steps of Step size. |
| `ITI enforced non-lick` | `ITIisENL` | On: a lick during the ITI starts an ENL penalty, after which the ITI starts again. |
| `ENL penalty (ms)` | `ENLPenaltyDuration` | Duration of the ENL penalty. |
| `Cue duration (ms)` | `CueTime(ms)` | Duration of the cue. |
| `Cue penalty (ms)` | `CuePenalty(ms)` | Above 0: a lick during the cue waits this long and restarts the trial from the ITI. 0: licks are allowed. |
| `Selection duration (ms)` | `SelectionTime(ms)` | Response window after the cue. No lick is an omission. |
| `Fails until reward` | `FailsUntilReward` | Gives a free reward after this many failed trials in a row. 0 switches it off. |
| `Reward outcome (ms)` | `CorrectTime(ms)` | Time after a correct trial before the next trial starts. |
| `No-rew outcome (ms)` | `IncorrectTime(ms)` | Time after an incorrect trial or an omission before the next trial starts. |
| `Reward delay (ms)` | `RewardDelay(ms)` | Time between the correct response and the reward. |
| `Rewarded trials (%)` | `RewardProbability` | Chance that a correct trial is rewarded. CS minus is never rewarded. |
| `Reward size` Min, Max, Step size | `MinReward(ms)`, `MaxReward(ms)`, `RewardStep` | Valve opening time, drawn between Min and Max in steps of Step size. |
| `Error light duration (ms)` | `DurationErrorLight` | Time the error light is on after an incorrect trial, an omission or a failed stop. 0 switches it off. |
| `# Go licks` | `GoNumberLicks` | Go trials: licks needed within Selection duration. |
| `Nogo duration (ms)` | `NogoHoldDuration` | Nogo trials: time after the cue without licking. |
| `# Selection licks` | `StopNumberLicks` | Stop-signal Reward trials: licks needed within Selection duration. |
| `SSD staircase` | `SSDStaircase` | Off: stop onset drawn at random. On: starts halfway, one step longer after a successful stop, one step shorter after a failed stop. |
| `Stop onset (ms)` Min, Max, Step size | `SSDMin(ms)`, `SSDMax(ms)`, `SSDStep(ms)` | Time from the start of the selection window to the stop cue. |
| `Ratio type` | `RatioFixed` | Fixed: same number of licks every trial. Progressive: the number grows every trial. |
| `# PR licks` | `PRNumberStartLicks` | Progressive ratio: licks needed on the first trial, growing about 22 percent per trial. |
| `# FR licks` | `FRNumberLicks` | Fixed ratio: licks needed on every trial. |
| `Free reward trials (%)` | `RandomRewardProb` | Pavlovian: share of trials with a reward but no cue. 0 switches it off. |

### Execute experiment

| GUI field | Settings file | What it does |
|---|---|---|
| `Event` |  | Current task state. |
| `Block` |  | Current block type. |
| `Run Time` |  | Time since the session started, in seconds. |
| `Load settings` |  | Loads a settings file and sends all values to the Teensy. |
| `Start experiment` |  | Starts the session. |
| `Delay start session (sec)` | `TaskStartDelay` | Seconds between Start experiment and the first trial. |
| `Subject name` | `AnimalName` | Name used for the data folder and files. Type it after loading settings. |
| `Rewards` | `MaxRewards` | Ends the session after this many rewards. 0 switches it off. |
| `Trials` | `MaxTrials` | Ends the session after this many trials. 0 switches it off. |
| `Time (min)` | `Timeout(min)` | Ends the session after this many minutes. 0 switches it off. |
| `Omissions` | `MaxOmissions` | Ends the session after this many omissions in a row. 0 switches it off. |
| `End of trial` |  | Ends the session after the current trial and saves the data. |
| `End of block` |  | Ends the session after the current block and saves the data. |
| `Immediate stop` |  | Ends the session now and saves the data with Bad in the file names. |
| `Re-save data` |  | Saves the session again in a new folder. |

### Manual triggering

| GUI field | Settings file | What it does |
|---|---|---|
| `Licks` |  | Licks since the last reset. |
| `Manual rewards` |  | Manual rewards since the last reset. |
| `Reset` |  | Sets the lick and manual reward counters to 0. |
| `Cue frequency (hz)` cue A | `ACueFreq(hz)` | Tone frequency of cue A. |
| `Cue frequency (hz)` cue B | `BCueFreq(hz)` | Tone frequency of cue B. |
| `Cue` cue A |  | Plays cue A. |
| `Cue` cue B |  | Plays cue B. |
| `Cues instructed` | `CuesInstructed` | Off: both cues play on both speakers. On: cue A only on speaker A, cue B only on speaker B. |
| `Reward` |  | Gives one reward of the current reward size. |
| `Trigger cue and manual reward` |  | On: a manual reward also plays the cue. |
| `Solenoid duration (ms)` |  | Valve opening time for calibration. Also sets Reward size Min and Max to this value. |
| `Calibrate` |  | Opens the valve 100 times for Solenoid duration. Press again to stop. |

### Session information

| GUI field | Settings file | What it does |
|---|---|---|
| `Trial in block` |  | Trial number in the current block. |
| `Reward in block` |  | Rewards in the current block, and the length of the block. |
| `Num trials` |  | Trials in the session so far. |
| `Num blocks` |  | Blocks in the session so far. |
| `Num rewards` |  | Rewards in the session so far. |
| `Free rewards` |  | Free rewards in the session so far. |
| `Reward prob` |  | 100 if the current trial is rewarded when correct, 0 if not. |
| `Reward size` |  | Valve opening time of the current trial. |
| `Trial performance` |  | One column per trial with licks and outcome, plus rows for stimulation, penalties and free rewards. |

### Optogenetics parameters

| GUI field | Settings file | What it does |
|---|---|---|
| `Optogenetic stimulation` | `Opto` | Switches optogenetics on or off. |
| `Block switch` | `OptoDuringBlockSwitch` | Stimulates in the ITI of the first trial of each new block. |
| `ITI` | `OptoDuringITI` | Stimulates at the start of the ITI. |
| `Cue` | `OptoDuringCue` | Stimulates at cue onset. |
| `Outcome` | `OptoDuringOutcome` | Stimulates at the start of the outcome period of every trial. |
| `Reward` | `OptoDuringConsumption` | Stimulates when the valve opens on a rewarded trial. |
| `Error` | `OptoDuringError` | Stimulates after an incorrect trial, an omission or a failed stop. Pavlovian: after a trial without reward. |
| `Trials with stimulation (%)` | `OptoProbability` | Chance that a stimulation opportunity is used, in percent. |
| `Correct trials before stimulation` | `CorrectTrialsBeforeOpto` | Correct trials in the current block before stimulation can start. 0: from the first trial. |
| `Stimulation delay (ms)` | `OptoDelay(ms)` | Time from the trigger event to light on. |
| `In block` | `AllowMultiStimBlock` | Off: at most one stimulation per block. On: every trial can be stimulated. |
| `ENL penalty` | `AllowMultiStimITI` | Stimulates again when the ITI restarts after an ENL penalty. |
| `Cue penalty` | `AllowMultiStimCue` | Stimulates again when the cue restarts after a cue penalty. |
| `Continuous stimulation` | `ContinuousOpto` | On: light on for the whole stimulation. Off: pulses. |
| `Stimulation duration (ms)` | `OptoDuration(ms)` | Total duration of one stimulation. |
| `Pulse duration (ms)` | `PulseDuration(ms)` | Duration of one light pulse. |
| `Stimulation frequency (Hz)` | `OptoFrequency(Hz)` | Pulse rate. |
| `Test stimulation` |  | Turns the light on until switched off, to test the light source. |
| `Power modulation (%)` | `OptoModulation` | Power level of the light, in percent. |
| `Constant modulation` | `OptoModContinuous` | Off: power level only during stimulation, for an LED driver or laser. On: power level all the time, for an AOM. |
| `Taper stimulation off (ms)` | `OptoTaperOff(ms)` | Last part of each stimulation in which the power ramps down to zero. |
| `Add distraction light` | `AddRandomOptoLight` | Flashes a separate light at random during the session to mask the stimulation light. |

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
