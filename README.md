# Karate API - Restful Booker

## Project Overview

This project automates REST API testing for the Restful Booker API using the Karate framework.
It covers complete CRUD operations — Authentication, Fetching, Creating, Updating, and Deleting bookings.

## Tools & Dependencies
Tool	
Karate (BDD-style)
Java
Maven	Build
JUnit 5

## Project Structure

```

Karate_RestfulBooker/
│
├── pom.xml                        # Maven dependencies and build configuration
├── src/
│   └── test/
│       └── java/
│           └── features/
|           │      └── RestfulBooker.feature    
│           └── runners/
│                  └── RestfulBookerRunner.java           

```                   

# Test Scenarios

## Scenario 1: Authentication
Endpoint: /auth
Method: POST
Creates a token using username and password.
Assertion: Response code = 200, token is a string.

## Scenario 2: Get Booking IDs by Check-in/Check-out
Endpoint: /booking
Method: GET
Fetches booking IDs filtered by query parameters.
Assertions: Response contains non-empty list of booking IDs.

## Scenario 3: Validate depositPaid for each booking
Loops through booking IDs and fetches each booking detail.
Assertions: All bookings have depositpaid = true.

## Scenario 4: Create New Booking (URL Encoded Example)
Endpoint: /booking
Method: POST
Creates a booking using application/x-www-form-urlencoded payload.
Assertions: Booking ID is generated and response headers are validated.

## Scenario 5: Update Existing Booking (PATCH)
Endpoint: /booking/{id}
Method: PATCH
Uses the authentication token from Scenario 1 (API Chaining).
Assertions: Firstname and Lastname are updated.

## Scenario 6: Delete Booking
Endpoint: /booking/{id}
Method: DELETE
Deletes the booking created earlier using token authentication.
Assertions: Response status 201 (Created) or 200 (OK).
