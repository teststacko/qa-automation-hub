package com.qahub.api.clients;

import com.qahub.api.models.Booking;
import io.restassured.RestAssured;
import io.restassured.http.ContentType;
import io.restassured.response.Response;

public class BookingClient {
    private final String baseUri;

    public BookingClient(String baseUri) {
        this.baseUri = baseUri;
    }

public Response createBooking(Booking booking) {
        return RestAssured.given()
                .baseUri(baseUri)
                .header("Content-Type", "application/json")
                .header("Accept", "application/json")
                .body(booking)
                .when()
                .post("/booking");
    }

    public Response getBooking(int bookingId) {
        return RestAssured.given()
                .baseUri(baseUri)
                .header("Accept", "application/json")
                .when()
                .get("/booking/{id}", bookingId);
    }

    public Response updateBooking(int bookingId, Booking booking, String token) {
        return RestAssured.given()
                .baseUri(baseUri)
                .header("Content-Type", "application/json")
                .header("Accept", "application/json")
                .cookie("token", token)
                .body(booking)
                .when()
                .put("/booking/{id}", bookingId);
    }

    public Response deleteBooking(int bookingId, String token) {
        return RestAssured.given()
                .baseUri(baseUri)
                .cookie("token", token)
                .when()
                .delete("/booking/{id}", bookingId);
    }
}