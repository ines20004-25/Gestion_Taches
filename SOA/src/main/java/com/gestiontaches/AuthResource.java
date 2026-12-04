
package com.gestiontaches;

import javax.ws.rs.*;
import javax.ws.rs.core.MediaType;
import javax.ws.rs.core.Response;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import java.security.SecureRandom;
import java.util.Base64;
import java.util.HashMap;
import java.util.Map;

import org.mindrot.jbcrypt.BCrypt;

@Path("/auth")
@Consumes(MediaType.APPLICATION_JSON)
@Produces(MediaType.APPLICATION_JSON)
public class AuthResource {

    private static final SecureRandom RANDOM = new SecureRandom();

    // =========================
    // INSCRIPTION
    // POST /auth/register
    // =========================
    @POST
    @Path("/register")
    public Response register(Map<String, String> data) {

        if (data == null) {
            return error(Response.Status.BAD_REQUEST,
                    "Donnees manquantes");
        }

        String email = data.get("email");
        String password = data.get("password");

        if (email == null || password == null) {
            return error(Response.Status.BAD_REQUEST,
                    "Email et mot de passe obligatoires");
        }

        email = email.trim().toLowerCase();

        if (!email.matches("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+$")) {
            return error(Response.Status.BAD_REQUEST,
                    "Adresse email invalide");
        }

        if (password.length() < 6) {
            return error(Response.Status.BAD_REQUEST,
                    "Le mot de passe doit contenir au moins 6 caracteres");
        }

        String hashedPassword = BCrypt.hashpw(
                password,
                BCrypt.gensalt()
        );

        String sql =
                "INSERT INTO utilisateurs(email, password) VALUES(?, ?)";

        try (Connection conn = DatabaseHelper.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, email);
            stmt.setString(2, hashedPassword);

            stmt.executeUpdate();

            int userId;

            try (PreparedStatement idStmt =
                         conn.prepareStatement("SELECT last_insert_rowid()");
                 ResultSet rs = idStmt.executeQuery()) {

                if (!rs.next()) {
                    return error(Response.Status.INTERNAL_SERVER_ERROR,
                            "Impossible de creer le compte");
                }

                userId = rs.getInt(1);
            }

            String token = createSession(conn, userId);

            Map<String, Object> result = new HashMap<>();
            result.put("message", "Compte cree avec succes");
            result.put("token", token);
            result.put("email", email);

            return Response.status(Response.Status.CREATED)
                    .entity(result)
                    .build();

        } catch (SQLException e) {

            if (e.getMessage() != null &&
                    e.getMessage().toLowerCase().contains("unique")) {
                return error(Response.Status.CONFLICT,
                        "Cette adresse email existe deja");
            }

            e.printStackTrace();

            return error(Response.Status.INTERNAL_SERVER_ERROR,
                    "Erreur lors de la creation du compte");

        } catch (Exception e) {
            e.printStackTrace();

            return error(Response.Status.INTERNAL_SERVER_ERROR,
                    "Erreur serveur");
        }
    }

    // =========================
    // CONNEXION
    // POST /auth/login
    // =========================
    @POST
    @Path("/login")
    public Response login(Map<String, String> data) {

        if (data == null) {
            return error(Response.Status.BAD_REQUEST,
                    "Donnees manquantes");
        }

        String email = data.get("email");
        String password = data.get("password");

        if (email == null || password == null) {
            return error(Response.Status.BAD_REQUEST,
                    "Email et mot de passe obligatoires");
        }

        email = email.trim().toLowerCase();

        String sql =
                "SELECT id, password FROM utilisateurs WHERE email = ?";

        try (Connection conn = DatabaseHelper.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, email);

            try (ResultSet rs = stmt.executeQuery()) {

                if (!rs.next()) {
                    return error(Response.Status.UNAUTHORIZED,
                            "Email ou mot de passe incorrect");
                }

                int userId = rs.getInt("id");
                String hashedPassword = rs.getString("password");

                if (!BCrypt.checkpw(password, hashedPassword)) {
                    return error(Response.Status.UNAUTHORIZED,
                            "Email ou mot de passe incorrect");
                }

                String token = createSession(conn, userId);

                Map<String, Object> result = new HashMap<>();
                result.put("message", "Connexion reussie");
                result.put("token", token);
                result.put("email", email);

                return Response.ok(result).build();
            }

        } catch (Exception e) {
            e.printStackTrace();

            return error(Response.Status.INTERNAL_SERVER_ERROR,
                    "Erreur lors de la connexion");
        }
    }

    // =========================
    // CREATION D'UNE SESSION
    // =========================
    private String createSession(Connection conn, int userId)
            throws Exception {

        byte[] randomBytes = new byte[32];
        RANDOM.nextBytes(randomBytes);

        String token = Base64.getUrlEncoder()
                .withoutPadding()
                .encodeToString(randomBytes);

        String sql =
                "INSERT INTO sessions(token, user_id) VALUES(?, ?)";

        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, token);
            stmt.setInt(2, userId);
            stmt.executeUpdate();
        }

        return token;
    }

    // =========================
    // REPONSE D'ERREUR JSON
    // =========================
    private Response error(Response.Status status, String message) {

        Map<String, String> result = new HashMap<>();
        result.put("error", message);

        return Response.status(status)
                .entity(result)
                .build();
    }
}
