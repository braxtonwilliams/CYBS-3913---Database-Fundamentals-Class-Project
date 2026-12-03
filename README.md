# Workout log

A workout tracker kept in MariaDB. The database is named Workout_Database, and the page is index.php.

You can save people, workouts, sets, body weight, and exercises with the muscles they use.

## Setup

1. Start Apache and MySQL in XAMPP.
2. Workout_Database has to already be in MySQL, with its tables and rules.
3. Keep this folder in htdocs/workout-manager.
4. The page signs in as root with a blank password. Change that at the top of index.php if yours is different.
5. Open [http://localhost/workout-manager/](http://localhost/workout-manager/).

## What is stored

- Users are the people.
- Bodyweight_History is their weigh-ins.
- Sessions is one row per workout, with a start, an end, and a status.
- Session_Sets is the sets in a workout.
- Exercises and Muscles are the lists you pick from.
- Exercise_Muscles says which muscles an exercise uses: primary, secondary, or stabilizer.

## What the database checks

- Email and phone have to be unique. Weight, reps, height, and status have to stay in range.
- A date cannot be in the future. Phone numbers are stored in one format. A set has to sit inside its workout. One person cannot have overlapping workouts, or a workout longer than 12 hours.
- Ending a workout with no sets throws it out instead of saving it.
- A bodyweight exercise is saved as the latest weigh-in plus any added weight. With no weigh-in, only the added weight is saved.
- age, bmi, bmi_category, estimated_1rm, and latest_bodyweight are functions.
- start_session, end_session, add_set, update_set, delete_set, log_bodyweight, and delete_bodyweight are procedures. A bad call comes back as a short message.
- user_summary, exercise_progress, and muscle_volume fill in the totals on the page.
- session_summary, personal_records, and exercise_library are views. The lookups the page uses most have indexes.

## Testing

Bad input is refused by the checks and triggers. A weigh-in over 1500 lb, a future date, or a second open workout for the same person should fail instead of being saved.
