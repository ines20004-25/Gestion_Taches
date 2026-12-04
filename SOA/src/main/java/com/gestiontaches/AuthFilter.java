
package com.gestiontaches;

import javax.annotation.Priority;
import javax.ws.rs.Priorities;
import javax.ws.rs.container.ContainerRequestContext;
import javax.ws.rs.container.ContainerRequestFilter;
import javax.ws.rs.core.SecurityContext;
import javax.ws.rs.core.Response;
import javax.ws.rs.ext.Provider;

import java.io.IOException;
import java.security.Principal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

@Provider
@Priority(Priorities.AUTHENTICATION)
public class AuthFilter implements ContainerRequestFilter {

    @Override
    public void filter(ContainerRequestContext requestContext)
            throws IOException {

        String path = requestContext.getUriInfo().getPath();

        // Routes accessibles sans authentification
        if (path.equals("auth/register")
                || path.equals("auth/login")
                || path.equals("swagger")
                || path.startsWith("swagger/")
                || path.equals("openapi.json")
                || path.equals("openapi.yaml")) {
            return;
        }

        String authorization =
                requestContext.getHeaderString("Authorization");

        if (authorization == null ||
                !authorization.startsWith("Bearer ")) {

            requestContext.abortWith(
                    Response.status(Response.Status.UNAUTHORIZED)
                            .entity("Token absent ou invalide")
                            .build()
            );
            return;
        }

        String token = authorization.substring(7).trim();

        if (token.isEmpty()) {
            requestContext.abortWith(
                    Response.status(Response.Status.UNAUTHORIZED)
                            .entity("Token invalide")
                            .build()
            );
            return;
        }

        String sql = "SELECT user_id FROM sessions WHERE token = ?";

        try (Connection conn = DatabaseHelper.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, token);

            try (ResultSet rs = stmt.executeQuery()) {

                if (!rs.next()) {
                    requestContext.abortWith(
                            Response.status(Response.Status.UNAUTHORIZED)
                                    .entity("Session invalide ou expiree")
                                    .build()
                    );
                    return;
                }

                final String userId =
                        String.valueOf(rs.getInt("user_id"));

                // Identifier l'utilisateur authentifie
                SecurityContext oldContext =
                        requestContext.getSecurityContext();

                SecurityContext newContext = new SecurityContext() {

                    @Override
                    public Principal getUserPrincipal() {
                        return new Principal() {
                            @Override
                            public String getName() {
                                return userId;
                            }
                        };
                    }

                    @Override
                    public boolean isUserInRole(String role) {
                        return false;
                    }

                    @Override
                    public boolean isSecure() {
                        return oldContext.isSecure();
                    }

                    @Override
                    public String getAuthenticationScheme() {
                        return "Bearer";
                    }
                };

                requestContext.setSecurityContext(newContext);
            }

        } catch (Exception e) {
            e.printStackTrace();

            requestContext.abortWith(
                    Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                            .entity("Erreur lors de la verification du token")
                            .build()
            );
        }
    }
}
