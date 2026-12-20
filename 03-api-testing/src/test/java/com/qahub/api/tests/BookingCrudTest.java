package com.qahub.api.tests;

import com.qahub.api.clients.AuthClient;
import com.qahub.api.clients.BookingClient;
import com.qahub.api.models.Booking;
import com.qahub.api.models.BookingDates;
import io.restassured.response.Response;
import org.testng.Assert;
import org.testng.annotations.BeforeClass;
import org.testng.annotations.Test;

import static io.restassured.module.jsv.JsonSchemaValidator.matchesJsonSchemaInClasspath;

public class BookingCrudTest {
    private static final String BASE_URI = "https://restful-booker.herokuapp.com";

    private AuthClient authClient;
    private BookingClient bookingClient;
    private String token;
    private int bookingId;

    @BeforeClass
    public void setup() {
        authClient = new AuthClient(BASE_URI);
        bookingClient = new BookingClient(BASE_URI);
    }

    @Test(priority = 1)
    public void createAuthToken() {
        Response response = authClient.createToken("admin", "password123");

        Assert.assertEquals(response.statusCode(), 200);
        token = response.jsonPath().getString("token");
        Assert.assertNotNull(token, "Auth token should not be null");
    }

    @Test(priority = 2, dependsOnMethods = "createAuthToken")
    public void createBooking() {
        Booking payload = new Booking(
                "Rahul",
                "Sharma",
                250,
                true,
                new BookingDates("2026-12-20", "2026-12-25"),
                "Breakfast"
        );

        Response response = bookingClient.createBooking(payload);

        Assert.assertEquals(response.statusCode(), 200);
        bookingId = response.jsonPath().getInt("bookingid");
        Assert.assertTrue(bookingId > 0, "Booking ID should be positive");
        Assert.assertEquals(response.jsonPath().getString("booking.firstname"), "Rahul");
    }

    @Test(priority = 3, dependsOnMethods = "createBooking")
    public void getBookingAndValidateSchema() {
        Response response = bookingClient.getBooking(bookingId);

        Assert.assertEquals(response.statusCode(), 200);
        response.then().assertThat().body(matchesJsonSchemaInClasspath("schemas/booking-schema.json"));

        Booking actual = response.as(Booking.class);
        Assert.assertEquals(actual.getFirstname(), "Rahul");
        Assert.assertEquals(actual.getTotalprice(), 250);
    }

    @Test(priority = 4, dependsOnMethods = "getBookingAndValidateSchema")
    public void updateBooking() {
        Booking updatedPayload = new Booking(
                "Rahul",
                "Verma",
                300,
                false,
                new BookingDates("2026-12-21", "2026-12-26"),
                "Airport Pickup"
        );

        Response response = bookingClient.updateBooking(bookingId, updatedPayload, token);

        Assert.assertEquals(response.statusCode(), 200);
        Assert.assertEquals(response.jsonPath().getString("lastname"), "Verma");
        Assert.assertEquals(response.jsonPath().getInt("totalprice"), 300);
    }

    @Test(priority = 5, dependsOnMethods = "updateBooking")
    public void deleteBookingAndVerifyRemoval() {
        Response deleteResponse = bookingClient.deleteBooking(bookingId, token);
        // Restful-Booker returns 201 Created for successful DELETE
        Assert.assertEquals(deleteResponse.statusCode(), 201);

        Response getAfterDelete = bookingClient.getBooking(bookingId);
        Assert.assertEquals(getAfterDelete.statusCode(), 404);
    }
}