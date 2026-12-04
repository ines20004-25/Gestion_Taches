
package com.gestiontaches;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.Statement;
import java.sql.ResultSet;

public class DatabaseHelper {

    private static final String URL = "jdbc:sqlite:gestion_taches.db";

    public static Connection getConnection() throws Exception {
        return DriverManager.getConnection(URL);
    }

    public static void createTable() {

        try (Connection conn = getConnection();
             Statement stmt = conn.createStatement()) {

            // Table des utilisateurs
            String usersSql =
                    "CREATE TABLE IF NOT EXISTS utilisateurs (" +
                            "id INTEGER PRIMARY KEY AUTOINCREMENT, " +
                            "email TEXT NOT NULL UNIQUE, " +
                            "password TEXT NOT NULL" +
                            ")";

            stmt.execute(usersSql);

            // Table des sessions
            String sessionsSql =
                    "CREATE TABLE IF NOT EXISTS sessions (" +
                            "id INTEGER PRIMARY KEY AUTOINCREMENT, " +
                            "token TEXT NOT NULL UNIQUE, " +
                            "user_id INTEGER NOT NULL, " +
                            "FOREIGN KEY(user_id) REFERENCES utilisateurs(id) ON DELETE CASCADE" +
                            ")";

            stmt.execute(sessionsSql);

            // Table des taches (structure initiale conservee)
            String tasksSql =
                    "CREATE TABLE IF NOT EXISTS taches (" +
                            "id INTEGER PRIMARY KEY AUTOINCREMENT, " +
                            "titre TEXT NOT NULL, " +
                            "description TEXT, " +
                            "priorite TEXT NOT NULL, " +
                            "dateEcheance TEXT NOT NULL, " +
                            "statut INTEGER DEFAULT 0, " +
                            "user_id INTEGER" +
                            ")";

            stmt.execute(tasksSql);

            // Migration : ajouter user_id si la colonne n'existe pas
            boolean columnExists = false;

            try (ResultSet rs = stmt.executeQuery("PRAGMA table_info(taches)")) {
                while (rs.next()) {
                    if ("user_id".equalsIgnoreCase(rs.getString("name"))) {
                        columnExists = true;
                        break;
                    }
                }
            }

            if (!columnExists) {
                stmt.execute("ALTER TABLE taches ADD COLUMN user_id INTEGER");
                System.out.println("Colonne user_id ajoutee.");
            }

            System.out.println("Tables utilisateurs, sessions et taches creees avec succes.");

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
