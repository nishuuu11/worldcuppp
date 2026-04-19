#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

# Read the CSV file and insert teams and games
cat games.csv | while IFS=',' read year round winner opponent winner_goals opponent_goals
do
  # Skip the header line
  if [[ $year == "year" ]]
  then
    continue
  fi

  # Insert winner team if not exists
  $PSQL "INSERT INTO teams(name) VALUES('$winner') ON CONFLICT(name) DO NOTHING;"
  
  # Insert opponent team if not exists
  $PSQL "INSERT INTO teams(name) VALUES('$opponent') ON CONFLICT(name) DO NOTHING;"

  # Get the team IDs
  winner_id=$($PSQL "SELECT team_id FROM teams WHERE name='$winner';")
  opponent_id=$($PSQL "SELECT team_id FROM teams WHERE name='$opponent';")

  # Insert the game
  $PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES($year, '$round', $winner_id, $opponent_id, $winner_goals, $opponent_goals);"
done
