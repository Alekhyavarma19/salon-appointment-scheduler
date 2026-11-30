#! /bin/bash

PSQL="psql -X --username=freecodecamp --dbname=salon --no-align --tuples-only"

echo -e "\n~~~~~ MY SALON ~~~~~\n"

echo "Welcome to My Salon, how can I help you?"

while true
do
    SERVICES=$($PSQL -c "SELECT service_id, name FROM services ORDER BY service_id")

    echo "$SERVICES" | while IFS="|" read -r SERVICE_ID SERVICE_NAME
    do
        echo "$SERVICE_ID) $SERVICE_NAME"
    done

    read SERVICE_ID_SELECTED || exit 0

    if [[ $SERVICE_ID_SELECTED =~ ^[0-9]+$ ]]
    then
        SERVICE_NAME=$($PSQL -c "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")

        if [[ -n $SERVICE_NAME ]]
        then
            break
        fi
    fi

    echo -e "\nI could not find that service. What would you like today?"
done

echo -e "\nWhat's your phone number?"

read CUSTOMER_PHONE || exit 0

PHONE_SQL=${CUSTOMER_PHONE//\'/\'\'}

CUSTOMER_ID=$($PSQL -c "SELECT customer_id FROM customers WHERE phone = '$PHONE_SQL'")

if [[ -z $CUSTOMER_ID ]]
then
    echo -e "\nI don't have a record for that phone number, what's your name?"

    read CUSTOMER_NAME || exit 0

    NAME_SQL=${CUSTOMER_NAME//\'/\'\'}

    $PSQL -v ON_ERROR_STOP=1 -c "INSERT INTO customers(phone, name) VALUES('$PHONE_SQL', '$NAME_SQL')" > /dev/null || exit 1

    CUSTOMER_ID=$($PSQL -c "SELECT customer_id FROM customers WHERE phone = '$PHONE_SQL'")
else
    CUSTOMER_NAME=$($PSQL -c "SELECT name FROM customers WHERE customer_id = $CUSTOMER_ID")
fi

echo -e "\nWhat time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"

read SERVICE_TIME || exit 0

TIME_SQL=${SERVICE_TIME//\'/\'\'}

if $PSQL -v ON_ERROR_STOP=1 -c "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$TIME_SQL')" > /dev/null
then
    echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
else
    exit 1
fi

