package com.gestiontaches;

import javax.ws.rs.*;
import javax.ws.rs.core.MediaType;
import javax.ws.rs.core.Response;
import javax.ws.rs.core.Context;
import javax.ws.rs.core.SecurityContext;

import io.swagger.v3.oas.annotations.OpenAPIDefinition;
import io.swagger.v3.oas.annotations.info.Info;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.security.SecurityScheme;
import io.swagger.v3.oas.annotations.enums.SecuritySchemeType;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

@OpenAPIDefinition(
        info = @Info(
                title = "Gestion des Taches API",
                version = "1.0",
                description = "API REST pour la gestion des taches"
        )
)

@SecurityScheme(
        name = "BearerAuth",
        type = SecuritySchemeType.HTTP,
        scheme = "bearer",
        bearerFormat = "Token"
)

@SecurityRequirement(name = "BearerAuth")

@Path("/taches")
@Produces(MediaType.APPLICATION_JSON)
@Consumes(MediaType.APPLICATION_JSON)
public class TacheResource {

    // GET : afficher uniquement les taches de l'utilisateur connecte
    @GET
    public Response getTaches(
            @QueryParam("statut") Integer statut,
            @QueryParam("priorite") String priorite,
            @Context SecurityContext securityContext) {

        int userId = getUserId(securityContext);

        if (userId <= 0) {
            return Response.status(Response.Status.UNAUTHORIZED).build();
        }

        List<Tache> taches = new ArrayList<>();

        StringBuilder sql = new StringBuilder(
                "SELECT * FROM taches WHERE user_id = ?");

        if (statut != null) {
            sql.append(" AND statut = ?");
        }

        if (priorite != null && !priorite.trim().isEmpty()) {
            sql.append(" AND priorite = ?");
        }

        try (Connection conn = DatabaseHelper.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {

            int index = 1;
            ps.setInt(index++, userId);

            if (statut != null) {
                ps.setInt(index++, statut);
            }

            if (priorite != null && !priorite.trim().isEmpty()) {
                ps.setString(index++, priorite);
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    taches.add(new Tache(
                            rs.getInt("id"),
                            rs.getString("titre"),
                            rs.getString("description"),
                            rs.getString("priorite"),
                            rs.getString("dateEcheance"),
                            rs.getInt("statut")
                    ));
                }
            }

            return Response.ok(taches).build();

        } catch (Exception e) {
            e.printStackTrace();
            return Response.serverError()
                    .entity("Erreur lors de la lecture")
                    .build();
        }
    }

    // POST : ajouter une tache pour l'utilisateur connecte
    @POST
    public Response ajouterTache(
            Tache tache,
            @Context SecurityContext securityContext) {

        int userId = getUserId(securityContext);

        if (userId <= 0) {
            return Response.status(Response.Status.UNAUTHORIZED).build();
        }

        if (tache == null || tache.getTitre() == null
                || tache.getTitre().trim().isEmpty()
                || tache.getPriorite() == null
                || tache.getDateEcheance() == null) {

            return Response.status(Response.Status.BAD_REQUEST)
                    .entity("Les champs titre, priorite et dateEcheance sont obligatoires.")
                    .build();
        }

        String sql = "INSERT INTO taches " +
                "(titre, description, priorite, dateEcheance, statut, user_id) " +
                "VALUES (?, ?, ?, ?, ?, ?)";

        try (Connection conn = DatabaseHelper.getConnection();
             PreparedStatement ps = conn.prepareStatement(
                     sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setString(1, tache.getTitre());
            ps.setString(2, tache.getDescription());
            ps.setString(3, tache.getPriorite());
            ps.setString(4, tache.getDateEcheance());
            ps.setInt(5, tache.getStatut());
            ps.setInt(6, userId);

            ps.executeUpdate();

            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    tache.setId(keys.getInt(1));
                }
            }

            return Response.status(Response.Status.CREATED)
                    .entity(tache)
                    .build();

        } catch (Exception e) {
            e.printStackTrace();
            return Response.serverError()
                    .entity("Erreur lors de l'ajout")
                    .build();
        }
    }

    // PUT : modifier uniquement une tache appartenant a l'utilisateur
    @PUT
    @Path("/{id}")
    public Response modifierTache(
            @PathParam("id") int id,
            Tache tache,
            @Context SecurityContext securityContext) {

        int userId = getUserId(securityContext);

        if (userId <= 0) {
            return Response.status(Response.Status.UNAUTHORIZED).build();
        }

        if (tache == null || tache.getTitre() == null
                || tache.getTitre().trim().isEmpty()
                || tache.getPriorite() == null
                || tache.getDateEcheance() == null) {

            return Response.status(Response.Status.BAD_REQUEST)
                    .entity("Donnees invalides")
                    .build();
        }

        String sql = "UPDATE taches " +
                "SET titre = ?, description = ?, priorite = ?, " +
                "dateEcheance = ?, statut = ? " +
                "WHERE id = ? AND user_id = ?";

        try (Connection conn = DatabaseHelper.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, tache.getTitre());
            ps.setString(2, tache.getDescription());
            ps.setString(3, tache.getPriorite());
            ps.setString(4, tache.getDateEcheance());
            ps.setInt(5, tache.getStatut());
            ps.setInt(6, id);
            ps.setInt(7, userId);

            int lignes = ps.executeUpdate();

            if (lignes == 0) {
                return Response.status(Response.Status.NOT_FOUND)
                        .entity("Tache introuvable")
                        .build();
            }

            tache.setId(id);
            return Response.ok(tache).build();

        } catch (Exception e) {
            e.printStackTrace();
            return Response.serverError()
                    .entity("Erreur lors de la modification")
                    .build();
        }
    }

    // DELETE : supprimer uniquement une tache de l'utilisateur
    @DELETE
    @Path("/{id}")
    public Response supprimerTache(
            @PathParam("id") int id,
            @Context SecurityContext securityContext) {

        int userId = getUserId(securityContext);

        if (userId <= 0) {
            return Response.status(Response.Status.UNAUTHORIZED).build();
        }

        String sql = "DELETE FROM taches WHERE id = ? AND user_id = ?";

        try (Connection conn = DatabaseHelper.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, id);
            ps.setInt(2, userId);

            int lignes = ps.executeUpdate();

            if (lignes == 0) {
                return Response.status(Response.Status.NOT_FOUND)
                        .entity("Tache introuvable")
                        .build();
            }

            return Response.noContent().build();

        } catch (Exception e) {
            e.printStackTrace();
            return Response.serverError()
                    .entity("Erreur lors de la suppression")
                    .build();
        }
    }

    // PATCH : terminer uniquement une tache de l'utilisateur
    @PATCH
    @Path("/{id}")
    public Response terminerTache(
            @PathParam("id") int id,
            @Context SecurityContext securityContext) {

        int userId = getUserId(securityContext);

        if (userId <= 0) {
            return Response.status(Response.Status.UNAUTHORIZED).build();
        }

        String sql = "UPDATE taches SET statut = 1 " +
                "WHERE id = ? AND user_id = ?";

        try (Connection conn = DatabaseHelper.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, id);
            ps.setInt(2, userId);

            int lignes = ps.executeUpdate();

            if (lignes == 0) {
                return Response.status(Response.Status.NOT_FOUND)
                        .entity("Tache introuvable")
                        .build();
            }

            return Response.ok("Tache marquee comme terminee").build();

        } catch (Exception e) {
            e.printStackTrace();
            return Response.serverError()
                    .entity("Erreur lors du changement de statut")
                    .build();
        }
    }

    // Recuperer l'identifiant de l'utilisateur connecte depuis le Token
    private int getUserId(SecurityContext securityContext) {

        if (securityContext == null
                || securityContext.getUserPrincipal() == null) {
            return -1;
        }

        try {
            return Integer.parseInt(
                    securityContext.getUserPrincipal().getName()
            );
        } catch (NumberFormatException e) {
            return -1;
        }
    }
}