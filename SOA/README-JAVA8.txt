GESTION TACHES API - VERSION JAVA 8

Cette copie a ete adaptee pour Java 8:
- Jersey 2.x et javax.ws.rs pour REST
- JAX-WS Metro 2.3.x et javax.jws pour SOAP
- Swagger JAX-RS (javax)
- code Java 8 (pas de text blocks, pas de String.isBlank)

IMPORTANT:
1. Extraire ce dossier dans un emplacement simple, par exemple Desktop.
2. Ouvrir PowerShell dans ce dossier.
3. Verifier:
   java -version
   & "C:\apache-maven\bin\mvn.cmd" -version
   Les deux doivent indiquer Java 1.8.
4. Compiler:
   & "C:\apache-maven\bin\mvn.cmd" clean install
5. Demarrer:
   & "C:\apache-maven\bin\mvn.cmd" org.codehaus.mojo:exec-maven-plugin:3.5.0:java "-Dexec.mainClass=com.gestiontaches.Main"

REST: http://localhost:8081/
Swagger: http://localhost:8081/swagger
SOAP: http://localhost:8082/soap/planification
WSDL: http://localhost:8082/soap/planification?wsdl

Token REST:
gestion-taches-secret-2026

La base SQLite incluse est gestion_taches.db.
