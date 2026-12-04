
package com.gestiontaches;

public class Tache {

    private int id;
    private String titre;
    private String description;
    private String priorite;
    private String dateEcheance;
    private int statut;

    public Tache() {
    }

    public Tache(int id, String titre, String description,
                 String priorite, String dateEcheance, int statut) {
        this.id = id;
        this.titre = titre;
        this.description = description;
        this.priorite = priorite;
        this.dateEcheance = dateEcheance;
        this.statut = statut;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getTitre() {
        return titre;
    }

    public void setTitre(String titre) {
        this.titre = titre;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getPriorite() {
        return priorite;
    }

    public void setPriorite(String priorite) {
        this.priorite = priorite;
    }

    public String getDateEcheance() {
        return dateEcheance;
    }

    public void setDateEcheance(String dateEcheance) {
        this.dateEcheance = dateEcheance;
    }

    public int getStatut() {
        return statut;
    }

    public void setStatut(int statut) {
        this.statut = statut;
    }
}
