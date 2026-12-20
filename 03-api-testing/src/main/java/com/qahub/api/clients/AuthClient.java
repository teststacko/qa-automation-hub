package com.qahub.api.clients;

import io.restassured.RestAssured;
import io.restassured.http.ContentType;
import io.restassured.response.Response;

import java.util.Map;

public class AuthClient {
    private final String baseUri;

    public AuthClient(String baseUri) {
        this.baseUri = baseUri;
    }

    public Response createToken(String username, String password) {
        return RestAssured.given()
                .baseUri(baseUri)
                .contentType(ContentType.JSON)
                .body(Map.of("username", username, "password", password))
                .when()
                .post("/auth");
    }
}