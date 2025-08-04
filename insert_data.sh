#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

$PSQL "TRUNCATE TABLE games, teams RESTART IDENTITY CASCADE" # Vaciar tablas y reiniciar IDs

cat games.csv | while IFS=',' read year round winner opponent winner_goals opponent_goals
do
  if [[ $winner != "winner" ]]  # Salta el encabezado
  then
    # 1. Insertar o obtener ID del ganador (winner)
    WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$winner'")
    if [[ -z "$WINNER_ID" ]]  # Si no existe el equipo
    then
      $PSQL "INSERT INTO teams(name) VALUES('$winner')"
      WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$winner'")  # Obtiene el nuevo ID
    fi

    # 2. Insertar o obtener ID del oponente (opponent)
    OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$opponent'")
    if [[ -z "$OPPONENT_ID" ]]
    then
      $PSQL "INSERT INTO teams(name) VALUES('$opponent')"
      OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$opponent'")
    fi

    # 3. Insertar el partido en la tabla games (¡esto es lo que faltaba!)
    $PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES($year, '$round', $WINNER_ID, $OPPONENT_ID, $winner_goals, $opponent_goals)"
  fi
done