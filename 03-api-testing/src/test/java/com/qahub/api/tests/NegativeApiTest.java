package com.qahub.api.tests;

import com.qahub.api.clients.BookingClient;
import com.qahub.api.models.Booking;
import com.qahub.api.models.BookingDates;
import io.restassured.response.Response;
import org.testng.Assert;
import org.testng.annotations.BeforeClass;
import org.testng.annotations.Test;

public class NegativeApiTest {
    private static final String BASE_URI = "https://restful-booker.herokuapp.com";
    private BookingClient bookingClient;

    @BeforeClass
    public void setup() {
        bookingClient = new BookingClient(BASE_URI);
    }

    @Test
    public void getNonExistentBookingReturns404() {
        Response response = bookingClient.getBooking(99999999);
        Assert.assertEquals(response.statusCode(), 404);
    }

    @Test
    public void updateBookingWithInvalidTokenReturns403() {
        Booking payload = new Booking(
                "Invalid",
                "User",
                100,
                true,
                new BookingDates("2026-12-20", "2026-12-22"),
                "None"
        );

        Response response = bookingClient.updateBooking(1, payload, "invalid-token-123");
        Assert.assertEquals(response.statusCode(), 403);
    }

    @Test
    public void deleteBookingWithInvalidTokenReturns403() {
        Response response = bookingClient.deleteBooking(1, "invalid-token-123");
        Assert.assertEquals(response.statusCode(), 403);
    }
}