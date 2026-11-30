# Car Rental Platform

Projet d'apprentissage Java/Spring à deux : réserver un véhicule précis, puis apprendre à intégrer et expliquer les services distribués. **Ce dépôt est le socle technique, pas encore une application métier.** Les API de réservation, catalogue et paiement seront codées manuellement par le binôme.

| Application | Port local | Responsable | Rôle |
|---|---:|---|---|
| Gateway | 8080 | A | Point d'entrée HTTP, routage WebFlux |
| Fleet | 8081 | B | Catalogue, agences, horaires, tarifs |
| Booking | 8082 | A | Devis accepté, disponibilité, créneaux, réservation et planning |
| Payment | 8083 | A | Paiements et remboursements |
| Eureka Discovery | 8761 | A | Registre des instances |
| Config | 8888 | A | Configuration native depuis `config-repo/` |
| Keycloak | 8180 (réservé) | A | Sécurité, phase ultérieure |

Les services écoutent par défaut sur `127.0.0.1`. Signaler un conflit de ports avant de modifier la convention. Ce socle sans auth ne doit pas être exposé sur un réseau public.

## Prérequis et compilation

Java 21 (JDK) et Maven 3.6.3+ ; à la racine du dépôt :

```powershell
java -version
mvn -version
mvn clean verify
```

Le POM racine agrège les six POMs et importe le BOM Spring Cloud. Le couple **Spring Boot 4.0.10 / Spring Cloud 2025.1.5** est [compatible officiellement](https://spring.io/blog/2026/11/20/spring-cloud-2025-1-5-has-been-released/), et [Springdoc 3.0.x correspond à Boot 4.0.x](https://springdoc.org/#what-is-the-compatibility-matrix-of-springdoc-openapi-with-spring-boot) (version retenue : 3.0.3). ModelMapper 3.2.8 et WireMock 3.13.2 (tests Booking, artefact autonome pour isoler ses dépendances) sont épinglés dans le parent. JPA/Hibernate, H2, Lombok et Mockito suivent la gestion de Spring Boot. **Écart au prompt :** Boot 4 gère JUnit Jupiter 6 plutôt que 5 ; c'est requis par [l'intégration de test Spring Framework 7](https://docs.spring.io/spring/reference/7.0/testing/testcontext-framework/support-classes.html) et évite de revenir à [Spring Boot 3.5 / Spring Cloud 2025.0](https://spring.io/blog/2026/06/11/spring-cloud-2025-0-3-aka-northfields-has-been-released/), dont le train Cloud n'est plus maintenu en open source. Aucune classe de test Java métier n'est fournie ; le test d'intégration technique est le script ci-dessous.

## Démarrage autonome

Exemple Fleet, dans un terminal à la racine :

```powershell
mvn -pl backend/fleet-service spring-boot:run
```

Remplacer `fleet-service` par `booking-service` ou `payment-service` pour les autres applications. Le profil par défaut `local` désactive Config Client et Eureka ; aucun autre service n'est nécessaire. Pour compiler seulement Fleet : `mvn -pl backend/fleet-service clean verify`. Ces commandes fonctionnent aussi avec `mvn -f backend/fleet-service/pom.xml ...`.

- [Santé Fleet](http://127.0.0.1:8081/actuator/health), [Swagger UI](http://127.0.0.1:8081/swagger-ui/index.html), [JSON OpenAPI](http://127.0.0.1:8081/v3/api-docs).
- [Console H2 Fleet](http://127.0.0.1:8081/h2-console/) : URL JDBC `jdbc:h2:mem:fleet-db`, utilisateur `sa`, mot de passe vide. Adapter le port et le nom de la base pour Booking et Payment. La console reste désactivée en mode intégré et ne passe pas par la Gateway.
- H2 en mémoire disparaît à l'arrêt. Pour apprendre le mode fichier, dans **un seul** service local, lancer par exemple `mvn -pl backend/fleet-service spring-boot:run "-Dspring-boot.run.arguments=--spring.datasource.url=jdbc:h2:file:./.local/fleet-db"`. Le chemin est relatif au répertoire de travail de Java (le module avec `spring-boot:run`). Ne pas réutiliser le même fichier pour plusieurs services ; Git l'ignore. Utiliser l'URL fichier dans la console H2. Hibernate peut créer les tables après ajout manuel des entités ; ce n'est pas un substitut à Flyway ou à une recette PostgreSQL.

## Démarrage intégré

Ouvrir un terminal par ligne, à la racine, et attendre que les deux premiers services répondent sur `/actuator/health` avant de lancer les clients.

```powershell
mvn -pl backend/discovery-service spring-boot:run
mvn -pl backend/config-service spring-boot:run
mvn -pl backend/fleet-service spring-boot:run "-Dspring-boot.run.profiles=integrated"
mvn -pl backend/booking-service spring-boot:run "-Dspring-boot.run.profiles=integrated"
mvn -pl backend/payment-service spring-boot:run "-Dspring-boot.run.profiles=integrated"
mvn -pl backend/gateway-service spring-boot:run
```

Le profil par défaut de Config Server est `native`. Le mode intégré importe une configuration obligatoire à l'aide de `spring.config.import`, avec une URL configurable par `CONFIG_SERVER_URL`. Le serveur de configuration ne dépend pas d'Eureka. Config cherche `config-repo/` depuis la racine ou le module. Pour un JAR lancé hors du dépôt, fournir une URI de dossier absolue (par exemple `file:///C:/projets/car-rental-platform/config-repo/`) dans `CONFIG_REPO_LOCATION`. Dans le monde réel, n'y stocker aucun secret. Les clients utilisent `EUREKA_URL` si fournie.

Les routes Gateway visent `lb://fleet-service`, `lb://booking-service`, `lb://payment-service` sur `/api/v1/fleet/**`, `/api/v1/booking/**`, `/api/v1/payment/**`. Elles conservent le chemin complet. Il n'y a pas encore de contrôleurs métier : une route ne prouve pas qu'une API existe. `http://127.0.0.1:8761/` affiche le tableau de bord Eureka ; l'enregistrement peut prendre quelques secondes. Eureka enregistre des instances et reçoit des heartbeats ; Gateway demande une instance au load balancer et lui relaie la requête.

## Vérification reproductible sous Windows

Arrêter les instances de développement, puis :

```powershell
mvn clean verify
pwsh -NoProfile -File ./scripts/verify-local.ps1
```

Le script démarre les trois services autonomes, puis les six intégrés. Il vérifie Actuator, les consoles H2 locales, les paramètres renvoyés par Config Server, les quatre clients Eureka et un routage réel Gateway vers chacun des trois services. Les routes `/__local/health/...` n'existent que dans le profil Gateway supplémentaire `local-smoke` ; le script vérifie aussi qu'elles sont absentes sans lui. Les processus démarrés sont arrêtés par le script et leurs journaux restent dans `.local/smoke/`. Cibler une seule série avec `-Mode Autonomous` ou `-Mode Integrated`.

## Projet et publication

- [Diagramme éditable Draw.io](docs/architecture/car-rental.drawio) → ouvrir avec [diagrams.net](https://app.diagrams.net/), **Fichier → Ouvrir depuis → Appareil**.
- [Contrats API provisoires](docs/api-contracts/README.md), [règles de gestion](docs/business-rules/README.md), [décisions et limites](docs/architecture/phase-0-design.md).
- [Guide A](GUIDE_DEVELOPPEUR_A.md), [guide B](GUIDE_DEVELOPPEUR_B.md), [répartition](REPARTITION_BINOME.md), [progression](PROGRESS.md).
- [Rapport de vérification](docs/planning/rapport-phase-0.md).
- [Procédure GitHub et message au binôme](docs/planning/publication-github.md). Le projet du binôme est sur [GitHub](https://github.com/mohamedidrissnaour/CarRental/tree/master).
- [Dépôt pédagogique du professeur](https://github.com/mohamedYoussfi/micro-services-app/tree/main) : référence de lecture, pas le dépôt distant de ce projet.
