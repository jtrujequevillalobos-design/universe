#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

if [[ -z $1 ]]
then
  echo "Please provide an element as an argument."
else
  if [[ $1 =~ ^[0-9]+$ ]]
  then
    ATOMIC_NUMBER_QUERY="SELECT atomic_number FROM elements WHERE atomic_number=$1"
  else
    ATOMIC_NUMBER_QUERY="SELECT atomic_number FROM elements WHERE name='$1' OR symbol='$1'"
  fi

  ATOMIC_NUMBER=$($PSQL "$ATOMIC_NUMBER_QUERY")

  if [[ -z $ATOMIC_NUMBER ]]
  then
    echo "I could not find that element in the database."
  else
    NAME_SYMBOL_QUERY="SELECT name, symbol FROM elements WHERE atomic_number=$ATOMIC_NUMBER"
    NAME_SYMBOL=$($PSQL "$NAME_SYMBOL_QUERY")
    NAME=$(echo $NAME_SYMBOL | cut -d '|' -f 1 | sed 's/ *$//g')
    SYMBOL=$(echo $NAME_SYMBOL | cut -d '|' -f 2 | sed 's/^ *//g')

    PROPS_QUERY="SELECT types.type, properties.atomic_mass, properties.melting_point_celsius, properties.boiling_point_celsius FROM properties INNER JOIN types ON properties.type_id = types.type_id WHERE properties.atomic_number=$ATOMIC_NUMBER"
    PROPS=$($PSQL "$PROPS_QUERY")

    TYPE=$(echo $PROPS | cut -d '|' -f 1 | sed 's/ *$//g')
    MASS=$(echo $PROPS | cut -d '|' -f 2 | sed 's/^ *//g' | sed 's/ *$//g')
    MELTING=$(echo $PROPS | cut -d '|' -f 3 | sed 's/^ *//g' | sed 's/ *$//g')
    BOILING=$(echo $PROPS | cut -d '|' -f 4 | sed 's/^ *//g')

    echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELTING celsius and a boiling point of $BOILING celsius."
  fi
fi


# Este script consulta info de elementos
