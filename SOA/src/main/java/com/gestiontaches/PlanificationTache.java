package com.gestiontaches;

import javax.jws.WebMethod;
import javax.jws.WebService;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;

@WebService(
        serviceName = "PlanificationTache",
        targetNamespace = "http://gestiontaches.com/"
)
public class PlanificationTache {

    @WebMethod
    public long joursRestants(String dateEcheance) {
        try {
            LocalDate date = LocalDate.parse(dateEcheance);
            LocalDate aujourdHui = LocalDate.now();

            return ChronoUnit.DAYS.between(aujourdHui, date);

        } catch (Exception e) {
            throw new IllegalArgumentException(
                    "Date invalide. Format attendu : AAAA-MM-JJ"
            );
        }
    }

    @WebMethod
    public String niveauUrgence(
            String priorite,
            String dateEcheance) {

        long jours = joursRestants(dateEcheance);

        if (jours < 0) {
            long retard = Math.abs(jours);
            String unite = (retard == 1) ? " jour" : " jours";

            return "En retard : échéance dépassée de "
                    + retard + unite;
        }

        String unite = (jours == 1) ? " jour" : " jours";
        String message = "il reste " + jours + unite;

        if (priorite.equalsIgnoreCase("Haute") || jours <= 2) {
            return "Urgent : " + message;
        }

        if (priorite.equalsIgnoreCase("Moyenne") || jours <= 7) {
            return "Moyen : " + message;
        }

        return "Faible : " + message;
    }
}
