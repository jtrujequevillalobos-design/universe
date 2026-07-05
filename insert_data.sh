#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

echo $($PSQL "TRUNCATE TABLE games, teams")

# 1. Sacar equipos únicos del CSV e insertarlos
UNIQUE_TEAMS=$(tail -n +2 games.csv | awk -F',' '{print $3; print $4}' | sort -u)

while read -r TEAM
do
  if [[ -n $TEAM ]]
  then
    INSERT_RESULT=$($PSQL "INSERT INTO teams(name) VALUES('$TEAM')")
    if [[ $INSERT_RESULT == "INSERT 0 1" ]]
    then
      echo "Added team $TEAM"
    fi
  fi
done <<< "$UNIQUE_TEAMS"

# 2. Traer todos los ids de equipos en una sola consulta
declare -A TEAM_ID

while IFS='|' read -r ID NAME
do
  if [[ -n $ID ]]
  then
    TEAM_ID[$NAME]=$ID
  fi
done <<< "$($PSQL "SELECT team_id, name FROM teams")"

# 3. Insertar los juegos usando el array
cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
  if [[ $YEAR != "year" ]]
  then
    WINNER_ID=${TEAM_ID[$WINNER]}
    OPPONENT_ID=${TEAM_ID[$OPPONENT]}

    INSERT_GAME_RESULT=$($PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES($YEAR, '$ROUND', $WINNER_ID, $OPPONENT_ID, $WINNER_GOALS, $OPPONENT_GOALS)")

    if [[ $INSERT_GAME_RESULT == "INSERT 0 1" ]]
    then
      echo "Added game $ROUND $YEAR $WINNER vs $OPPONENT"
    fi
  fi
done