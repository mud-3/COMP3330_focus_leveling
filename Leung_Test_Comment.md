# Focus Leveling App Test Log
# Date: [2025-11-23]
# Tester: [Leung]
# Device: [Huawei Y9 Prime 2019, Android 10]
# App Version: [e.g., 1.0-debug]

## Detailed Logs
### Test #1: App Launch
- Steps: Opened app for first time.
- Expected: Home screen loads.
- Actual: Loaded, no crash.
- Notes: Good, but slow on first load.

### Test #2: Add Task
- Steps: Added task "Study Math".
- Expected: Task in list.
- Actual: Task loaded.
- Notes: Good.

### Test #3: Hp bar
- Steps: Start task "Study Math".
- Expected: During completion, the HP bar keeps reducing.
- Actual: HP reduced 1 after 1min, but the Dev option doesn't work.
- Notes: Should fix the logic of HP bar reduction based on the timer.

### Test #3: Complete Task
- Steps: Complete task "Study Math".
- Expected: XP gain.
- Actual: XP correctly gained.
- Notes: Good.

### Test #4: Check category
- Steps: Added a task to the category "Travel".
- Expected: Correctly display the time spent on Travel on Analytics.
- Actual: Shown correctly.
- Notes: Good.

### Test #5: Added customised category
- Steps: Added a new category "Fuck".
- Expected: Category "Fuck" added and changeable in color and icon.
- Actual: Work as expected.
- Notes: Good.

### Test #6: Record Session
- Steps: Record the completion of the task "Study Math" for 4 hours.
- Expected: XP should be gained, and the calendar updated.
- Actual: Work as expected.
- Notes: Good.

### Test #7: Fake Session Record
- Steps: Added fake recording session.
- Expected: It should detect that there are no previously completed tasks and that they have been updated.
- Actual: It didn't detect.
- Notes: Fix it, or add a notice for the user not to set a fake session.

### Test #8: Check-in button test
- Steps: Click on the check-in button.
- Expected: Correctly check in on the first time, XP gained.
- Actual: Work as expected.
- Notes: Good.

### Test #9: Duplicate clicking the check-in button
- Steps: Click the check-in button multiple times.
- Expected: Show message "You have already checked in today" once.
- Actual: Message shown by the time of clicking.
- Notes: Add a flag to reduce duplicate messages.

### Test #10: Duplicate clicking the Dev Option
- Steps: Click the Dec Option button multiple times.
- Expected: Show message "Dev +10 mins" once.
- Actual: Message shown by the time of clicking.
- Notes: Add a flag to reduce duplicate messages (Message keeps popping is unnecessary, or remove the message since it is obvious in the timer).

### Test #11: Trophy display
- Steps: Get a trophy and check in Analytics.
- Expected: Display well.
- Actual: The trophy "Experienced Traveller" is too long, and the word is split.
- Notes: Smaller text/ Larger display text field.

### Test #12: Multiple Tasks And Display Overflow
- Steps: Add tasks with different difficulty levels and lengths.
- Expected: List well, and can be sorted when "Start Leveling Up!".
- Actual: No matter the energy level, the task sorting remains unchanged (<img width="404" height="845" alt="image" src="https://github.com/user-attachments/assets/f815285f-d4a4-4fff-942c-8b1300014a0b" /> <img width="417" height="836" alt="image" src="https://github.com/user-attachments/assets/2f06347e-ea92-4a7a-9b9f-6b7f352b4fa1" />
). There are Overflow issue on icon (Top Bar) & task with long desription (33Health<img width="387" height="151" alt="image" src="https://github.com/user-attachments/assets/174e1f82-09ea-45bf-b726-e607b9c90eb1" />
, 23relax<img width="420" height="866" alt="image" src="https://github.com/user-attachments/assets/e7c73f9d-8952-4f4b-a3f6-3248d9dd9cde" />
, 32relax<img width="374" height="143" alt="image" src="https://github.com/user-attachments/assets/753a3362-5876-4527-92b9-eb73dd79d6cc" />
)
- Notes: Add a flag to reduce duplicate messages.
