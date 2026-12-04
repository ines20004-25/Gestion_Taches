package com.gestiontaches;

import org.glassfish.grizzly.http.server.HttpServer;
import org.glassfish.jersey.grizzly2.httpserver.GrizzlyHttpServerFactory;
import org.glassfish.jersey.server.ResourceConfig;
import io.swagger.v3.jaxrs2.integration.resources.OpenApiResource;

import javax.xml.ws.Endpoint;
import java.net.URI;

public class Main {

    public static void main(String[] args) throws Exception {

        // Creation de la base de donnees
        DatabaseHelper.createTable();

        // Demarrage du serveur REST
        URI uri = URI.create("http://localhost:8081/");

        ResourceConfig config = new ResourceConfig()
                .packages("com.gestiontaches")
                .register(OpenApiResource.class);

        HttpServer restServer =
                GrizzlyHttpServerFactory.createHttpServer(uri, config);

        System.out.println("REST API demarree sur http://localhost:8081/");
        System.out.println("Swagger : http://localhost:8081/swagger");

        // Publication du Web Service SOAP
        Endpoint soapEndpoint = Endpoint.publish(
                "http://localhost:8082/soap/planification",
                new PlanificationTache()
        );

        System.out.println("SOAP demarre sur http://localhost:8082/soap/planification");
        System.out.println("WSDL : http://localhost:8082/soap/planification?wsdl");

        System.out.println("Appuyez sur Entree pour arreter les serveurs.");

        System.in.read();

        soapEndpoint.stop();
        restServer.shutdownNow();
    }
}
