#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

if [[ -z $1 ]]; then
  echo "Please provide an element as an argument."
  exit 0
fi

INPUT="$1"

if [[ $INPUT =~ ^[0-9]+$ ]]; then
  WHERE_CLAUSE="e.atomic_number = $INPUT"
else
  ATOMIC_NUMBER=$($PSQL "SELECT atomic_number FROM elements WHERE symbol ILIKE '$INPUT' LIMIT 1;")
  if [[ -n $ATOMIC_NUMBER ]]; then
    WHERE_CLAUSE="e.atomic_number = $ATOMIC_NUMBER"
  else
    ATOMIC_NUMBER=$($PSQL "SELECT atomic_number FROM elements WHERE name ILIKE '$INPUT' LIMIT 1;")
    if [[ -n $ATOMIC_NUMBER ]]; then
      WHERE_CLAUSE="e.atomic_number = $ATOMIC_NUMBER"
    else
      WHERE_CLAUSE="e.atomic_number = -1" 
    fi
  fi
fi

ROW=$($PSQL "
SELECT e.atomic_number,
       e.name,
       e.symbol,
       t.type,
       p.atomic_mass,
       p.melting_point_celsius,
       p.boiling_point_celsius
FROM elements e
JOIN properties p USING(atomic_number)
JOIN types t USING(type_id)
WHERE $WHERE_CLAUSE;
")

if [[ -z $ROW ]]; then
  echo "I could not find that element in the database."
  exit 0
fi


IFS='|' read -r ATOMIC_NUMBER NAME SYMBOL TYPE MASS MELT BOIL <<< "$ROW"


echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELT celsius and a boiling point of $BOIL celsius."
