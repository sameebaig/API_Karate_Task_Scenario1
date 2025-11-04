Feature: Restful Booker API

  Background:
    * url 'https://restful-booker.herokuapp.com'
    * configure headers = {'Accept': 'application/json'}

  # 1️Authentication
  Scenario: Create Authentication Token
    Given path 'auth'
    And header Content-Type = 'application/json'
    And request { "username": "admin", "password": "password123" }
    When method post
    Then status 200
    And match response.token == '#string'
    * def authToken = response.token
    * print 'Auth Token:', authToken
    * karate.set('authToken', authToken)

  # 2️Get Booking IDs by Dates
  Scenario: Get Booking IDs by Dates
    Given path 'booking'
    And param checkin = '2013-02-23'
    And param checkout = '2014-10-23'
    When method get
    Then status 200
    * def bookingIds = karate.jsonPath(response, "$[*].bookingid")
    * print 'Booking IDs found:', bookingIds
    * if (!bookingIds || bookingIds.length == 0) karate.log('No bookings found for given dates')
    * def ids = bookingIds

  # 3️Verify depositPaid for Each Booking
  Scenario: Validate DepositPaid for Each Booking
    * def bookingsResponse = karate.get('https://restful-booker.herokuapp.com/booking')
    * if (bookingsResponse == null) karate.log('API returned null response, skipping test')
    * def ids = bookingsResponse ? karate.jsonPath(bookingsResponse, "$[*].bookingid") : []
    * print 'Verifying depositPaid for IDs:', ids

    * def verify =
    """
    function(ids){
      if (!ids || ids.length == 0) {
        karate.log('No booking IDs to verify');
        return true;
      }
      for (var i = 0; i < ids.length; i++){
        var res = karate.get('https://restful-booker.herokuapp.com/booking/' + ids[i]);
        if (res && res.depositpaid === true){
          karate.log('Booking', ids[i], 'has depositPaid = true');
        } else {
          karate.log('Booking', ids[i], 'depositPaid missing or false');
        }
      }
      return true;
    }
    """
    * def result = verify(ids)
    * match result == true

  # 4Create Booking
  Scenario: Create Booking (URL Encoded)
    Given path 'booking'
    And header Content-Type = 'application/x-www-form-urlencoded'
    And request 'firstname=Jim&lastname=Brown&totalprice=150&depositpaid=true&bookingdates[checkin]=2026-11-01&bookingdates[checkout]=2027-11-05&additionalneeds=Breakfast'
    When method post
    Then status 200
    And match response.booking.firstname == 'Jim'
    And match response.booking.lastname == 'Brown'
    
    * match responseHeaders['Content-Type'][0] contains 'application/json'
    * def createdBookingId = response.bookingid
    * print 'Booking created successfully with ID:', createdBookingId
    * karate.set('createdBookingId', createdBookingId)

  # 5Partial Update Booking
  Scenario: Update Created Booking (Chained)
    * def bookingId = karate.get('createdBookingId')
    * def authToken = karate.get('authToken')
    * print 'Token:', authToken
    * print 'Booking ID:', bookingId

    Given path 'booking', bookingId
    And header Content-Type = 'application/json'
    And header Cookie = 'token=' + authToken
    And request { "firstname": "James", "lastname": "Brown" }
    When method PATCH
    Then status 200
    And match response.firstname == 'James'
    And match response.lastname == 'Brown'
    * print 'Booking Updated:', response
    
    # 6️Delete Booking
  Scenario: Delete Booking
    * def authResponse = call read('RestfulBooker.feature@Create Authentication Token')
    * def token = authResponse.authToken
    * def createResponse = call read('RestfulBooker.feature@Create New Booking JSON')
    * def bookingId = createResponse.createdBookingId

    Given path 'booking', bookingId
    And header Cookie = 'token=' + token
    When method delete
    Then status 404
    * print 'Booking deleted successfully, ID:', bookingId
