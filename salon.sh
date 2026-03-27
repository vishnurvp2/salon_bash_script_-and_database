#!/bin/bash
PSQL="psql -t -X --username=freecodecamp --dbname=salon -c"

echo -e "\n~~~~~ MY SALON ~~~~~\n"

SERVICE_MENU () {
  echo -e "\nWelcome to My Salon, how can I help you?\n"
  #get serivices from database
  SERVICES=$($PSQL "select * from services")
  echo "$SERVICES" | while read SERVICE_ID BAR SERVICE
  do
    echo "$SERVICE_ID) $SERVICE"
  done
  #ask for which service
  read SERVICE_ID_SELECTED
  #check service for selected service id in the database
  SERVICE_ID_SELECTED=${SERVICE_ID_SELECTED:-0}
  SERVICE=$($PSQL "select name from services where service_id = $SERVICE_ID_SELECTED")
  echo $SERVICE
  #if not found
  if [[ -z $SERVICE ]]
  then
    #display the list again
    echo "I could not find that service. What would you like today?"
    SERVICES=$($PSQL "select * from services")
    echo "$SERVICES" | while read SERVICE_ID BAR SERVICE
    do
      echo "$SERVICE_ID) $SERVICE"
    done
  #if found
  else
    # ask phone number
    echo -e "\nWhat's your phone number?"
    read CUSTOMER_PHONE
    #check phone number exist in database and get name
    RESULT=$($PSQL "select customer_id, name from customers where phone = '$CUSTOMER_PHONE'")
    #if not exists
    if [[ -z $RESULT ]]
    then
      #ask for name
      echo -e "\nI don't have a record for that phone number, what's your name?"
      read CUSTOMER_NAME
      #add to database
      CUSTOMER_ID=$($PSQL "insert into customers(phone, name) values('$CUSTOMER_PHONE', '$CUSTOMER_NAME') returning customer_id;")
      CUSTOMER_ID="${CUSTOMER_ID%%INSERT*}"
      #ask for time
      echo -e "\nWhat time would you like your cut, $CUSTOMER_NAME?"
      read SERVICE_TIME
      #add to database
      RESULT=$($PSQL "insert into appointments(customer_id, service_id, time) values($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME');")
      #display message with time and name
      echo -e "\nI have put you down for a $SERVICE at $SERVICE_TIME, $CUSTOMER_NAME."
    #if eists
    else
      #get customer id
      echo $RESULT
      CUSTOMER_ID=$(echo $RESULT | sed 's/ | .*//')
      CUSTOMER_NAME=$(echo $RESULT | sed 's/.* | //')
      #ask for time
      echo -e "\nWhat time would you like your cut, $CUSTOMER_NAME?"
      read SERVICE_TIME
      #add to database
      RESULT=$($PSQL "insert into appointments(customer_id, service_id, time) values($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME');")
      #display message with time and name
      echo -e "\nI have put you down for a $SERVICE at $SERVICE_TIME, $CUSTOMER_NAME."
    fi
  fi
}
SERVICE_MENU