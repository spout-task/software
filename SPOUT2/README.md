# SPOUT2, two-spout software

- `teensy_firmware/teensy2spout/teensy2spout.ino`, two-spout state-machine firmware.
- `matlab_GUI/SPOUT2.mlapp`, MATLAB App Designer GUI (`SPOUTConnect.m` handles serial, `func_set_tooltips_spout2.m` sets the hover help).

**Tasks:** uninstructed LL/LR, instructed LL/LR, two-armed bandit (2ABT), delayed-response (DR), Pavlovian conditioning.
Predefined settings: [settings repo, SPOUT2](https://github.com/spout-task/settings/tree/main/SPOUT2).

## GUI settings in `SPOUT2.mlapp`

A short explanation of every part of the GUI. The same text appears when you hover over a field in the GUI.
Settings file gives the name of the parameter in a settings CSV file.

* Each value is sent to the Teensy as soon as you change it.
* Fields that do not apply to the selected task are greyed out.
* Times are in milliseconds unless the label says otherwise.
* Min, Max and Step size: every trial (or block) gets a random value from Min to Max in steps of Step size.
* Close the GUI with the window close button to store the settings on the Teensy.

### Running a session

1. Upload `teensy2spout.ino` to the Teensy and start `SPOUT2.mlapp`.
2. Press `Load settings` and choose a settings file.
3. Type the `Subject name`.
4. Press `Start experiment`.
5. The session ends automatically or with one of the end buttons. The data are saved in `Documents\Behavior_Data\<date>_<subject name>`.

### Tasks

One task switch is on at a time.

| GUI field | Settings file | What it does |
|---|---|---|
| `LL/LR` | `taskLLLR` | LL/LR task. After the cue, lick the spout of the current block. |
| `2ABT` | `task2ABT` | Two armed bandit task. As LL/LR, but blocks reverse at random. |
| `DR` | `taskDR` | Delayed response task. Cue, delay and start cue, then lick the spout of the current block. |
| `Pavlovian` | `taskPavlovian` | Pavlovian task. The block cue plays and the block spout is rewarded with Rewarded trials (%). |

### Experimental parameters

| GUI field | Settings file | What it does |
|---|---|---|
| `Trials per block` Min, Max | `MinBlock`, `MaxBlock` | Sets Min and Max of both block types at once. |
| `Left blocks` Min, Max | `MinBlockLeft`, `MaxBlockLeft` | Trials in each left block, drawn between Min and Max. 2ABT: reversal possible after Min, forced after Max. |
| `Right blocks` Min, Max | `MinBlockRight`, `MaxBlockRight` | Trials in each right block, drawn between Min and Max. 2ABT: reversal possible after Min, forced after Max. |
| `Trial start` | `SpoutStart` | Block type of the first block of the session. |
| `Block switch after correct` | `BlockSwitchAfterCorrectTrials` | Off: a block ends after its number of trials. On: only correct trials count toward the block length. |
| `ITI duration (ms)` Min, Max, Step size | `MinITI(ms)`, `MaxITI(ms)`, `ITIStep` | Time between trials, drawn between Min and Max in steps of Step size. |
| `ITI enforced non-lick` | `ITIisENL` | On: a lick during the ITI starts an ENL penalty, after which the ITI starts again. |
| `ENL penalty (ms)` | `ENLPenaltyDuration` | Duration of the ENL penalty. |
| `Cue duration (ms)` | `CueTime(ms)` | Duration of the cue. |
| `Cue penalty (ms)` | `CuePenalty(ms)` | Above 0: a lick during the cue waits this long and restarts the trial from the ITI. 0: licks are allowed. |
| `Delay duration (ms)` | `DelayDuration(ms)` | DR: time between the cue and the start cue. |
| `Delay penalty (ms)` | `DelayPenalty(ms)` | DR: above 0, a lick during the delay waits this long and restarts the trial from the ITI. 0: licks are allowed. |
| `Start cue duration (ms)` | `StartCueDuration(ms)` | DR: duration of the start cue. |
| `Start cue penalty (ms)` | `StartCuePenalty(ms)` | DR: above 0, a lick during the start cue waits this long and restarts the trial from the ITI. 0: licks are allowed. |
| `Selection duration (ms)` | `SelectionTime(ms)` | Response window after the cue. The first lick is the choice. No lick is an omission. |
| `Fails until reward` | `FailsUntilReward` | Gives a free reward after this many failed trials in a row. 0 switches it off. |
| `Reward outcome (ms)` | `CorrectTime(ms)` | Time after a correct trial before the next trial starts. |
| `No-rew outcome (ms)` | `IncorrectTime(ms)` | Time after an incorrect trial or an omission before the next trial starts. |
| `Reward delay (ms)` | `RewardDelay(ms)` | Time between the correct response and the reward. |
| `Rewarded trials (%)` | `RewardProbability` | Chance that a correct choice is rewarded. A wrong choice is rewarded with the remaining chance. |
| `Left reward size` Min, Max, Step size | `MinLeft(ms)`, `MaxLeft(ms)`, `LeftStep` | Left valve opening time, drawn between Min and Max in steps of Step size. |
| `Right reward size` Min, Max, Step size | `MinRight(ms)`, `MaxRight(ms)`, `RightStep` | Right valve opening time, drawn between Min and Max in steps of Step size. |
| `Error light duration (ms)` | `DurationErrorLight` | Time the error light is on after a lick on the wrong spout. 0 switches it off. |
| `Lick after reward` | `PavlovianLickToStart` | Pavlovian: on, the next trial starts only after the animal licked the rewarded spout. |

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
| `Licks` left |  | Left licks since the last reset. |
| `Licks` right |  | Right licks since the last reset. |
| `Manual rewards` left |  | Manual left rewards since the last reset. |
| `Manual rewards` right |  | Manual right rewards since the last reset. |
| `Reset` |  | Sets the lick and manual reward counters to 0. |
| `Cue frequency (hz)` left | `LeftCueFreq(hz)` | Tone frequency of the left cue. |
| `Cue frequency (hz)` right | `RightCueFreq(hz)` | Tone frequency of the right cue. |
| `Cue` left |  | Plays the left cue. |
| `Cue` right |  | Plays the right cue. |
| `Cues instructed` | `CuesInstructed` | Off: the cue plays on both speakers. On: left cue only on the left speaker, right cue only on the right speaker. |
| `Reward` left |  | Gives one left reward of the current left reward size. |
| `Reward` right |  | Gives one right reward of the current right reward size. |
| `Trigger cue and manual reward` |  | On: a manual reward also plays the cue. |
| `Solenoid duration (ms)` left |  | Left valve opening time for calibration. Also sets Left reward size Min and Max to this value. |
| `Solenoid duration (ms)` right |  | Right valve opening time for calibration. Also sets Right reward size Min and Max to this value. |
| `Calibrate` left |  | Opens the left valve 100 times for Solenoid duration. Press again to stop. |
| `Calibrate` right |  | Opens the right valve 100 times for Solenoid duration. Press again to stop. |
| `Start cue Freq (hz)` | `StartCueFreq(hz)` | DR: tone frequency of the start cue. |
| `Start cue` |  | DR: plays the start cue. |

### Session information

| GUI field | Settings file | What it does |
|---|---|---|
| `Trial in block` |  | Trial number in the current block. |
| `Reward in block` |  | Rewards in the current block, and the length of the block. |
| `Left t2r` |  | Average number of trials until the first reward in left blocks. |
| `Right t2r` |  | Average number of trials until the first reward in right blocks. |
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
| `Delay` | `OptoDuringDelay` | DR: stimulates at the start of the delay. |
| `Start Cue` | `OptoDuringStartCue` | DR: stimulates at start cue onset. |
| `Outcome` | `OptoDuringOutcome` | Stimulates at the start of the outcome period of every trial. |
| `Reward` | `OptoDuringConsumption` | Stimulates when the valve opens on a rewarded trial. |
| `Error` | `OptoDuringError` | Stimulates after a lick on the wrong spout. Pavlovian: after a trial without reward. |
| `Trials with stimulation (%)` | `OptoProbability` | Chance that a stimulation opportunity is used, in percent. |
| `Correct trials before stimulation` | `CorrectTrialsBeforeOpto` | Correct trials in the current block before stimulation can start. 0: from the first trial. |
| `Stimulation delay (ms)` | `OptoDelay(ms)` | Time from the trigger event to light on. |
| `In block` | `AllowMultiStimBlock` | Off: at most one stimulation per block. On: every trial can be stimulated. |
| `ENL penalty` | `AllowMultiStimITI` | Stimulates again when the ITI restarts after an ENL penalty. |
| `Cue penalty` | `AllowMultiStimCue` | Stimulates again when the cue restarts after a cue penalty. |
| `Delay penalty` | `AllowMultiStimDelay` | DR: stimulates again when the delay restarts after a delay penalty. |
| `Start cue penalty` | `AllowMultiStimStartCue` | DR: stimulates again when the start cue restarts after a start cue penalty. |
| `Continuous stimulation` | `ContinuousOpto` | On: light on for the whole stimulation. Off: pulses. |
| `Stimulation duration (ms)` | `OptoDuration(ms)` | Total duration of one stimulation. |
| `Pulse duration (ms)` | `PulseDuration(ms)` | Duration of one light pulse. |
| `Stimulation frequency (Hz)` | `OptoFrequency(Hz)` | Pulse rate. |
| `Test stimulation` |  | Turns the light on until switched off, to test the light source. |
| `Power modulation (%)` | `OptoModulation` | Power level of the light, in percent. |
| `Constant modulation` | `OptoModContinuous` | Off: power level only during stimulation, for an LED driver or laser. On: power level all the time, for an AOM. |
| `Taper stimulation off (ms)` | `OptoTaperOff(ms)` | Last part of each stimulation in which the power ramps down to zero. |
| `Add distraction light` | `AddRandomOptoLight` | Flashes a separate light at random during the session to mask the stimulation light. |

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
